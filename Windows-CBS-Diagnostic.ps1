# Windows CBS diagnosis 1.1 - Windows PowerShell 5.1 and PowerShell 7.
# Reads Windows/log files only. Writes reports solely into a new output folder.
[CmdletBinding()]
param(
 [string[]]$LogPath,
 [string]$OutputDirectory,
 [ValidateRange(1,64)][int]$MaxLogFiles=6,
 [ValidateRange(1,128)][int]$TailMegabytes=16,
 [ValidateRange(10,5000)][int]$MaxEvidence=500,
 [switch]$LibraryOnly
)
$ErrorActionPreference='Stop'

function Protect-CbsText([string]$Text){
 if($null -eq $Text){return ''}
 $s=[regex]::Replace($Text,'(?i)([a-z]:[\\/](?:Users|Documents and Settings)[\\/])[^\\/\s"'']+','$1<USER>')
 $s=[regex]::Replace($s,'(?i)[a-z0-9._%+-]+@[a-z0-9.-]+\.[a-z]{2,}','<EMAIL>')
 return $s
}

function Get-CbsFileHash {
 [CmdletBinding()]
 param([Alias('Path')][string]$LiteralPath,[ValidateSet('SHA256')][string]$Algorithm='SHA256')
 $stream=$null;$sha=$null
 try{
  $stream=[IO.File]::Open($LiteralPath,[IO.FileMode]::Open,[IO.FileAccess]::Read,([IO.FileShare]::ReadWrite -bor [IO.FileShare]::Delete))
  $length=$stream.Length
  if($length -gt 16777216){throw 'File exceeds the bounded manifest/test hash limit (16 MiB)'}
  $buffer=New-Object byte[] ([int]$length)
  $count=0
  while($count -lt $buffer.Length){$n=$stream.Read($buffer,$count,$buffer.Length-$count);if(!$n){break};$count+=$n}
  if($count -ne $length -or $stream.Length -ne $length){throw 'File changed during hashing'}
  $sha=[Security.Cryptography.SHA256]::Create()
  $hash=[BitConverter]::ToString($sha.ComputeHash($buffer,0,$count)).Replace('-','')
  return [pscustomobject]@{Algorithm='SHA256';Hash=$hash}
 }finally{if($sha){$sha.Dispose()};if($stream){$stream.Dispose()}}
}
function Get-CbsTimestamp([string]$Line){
 $m=[regex]::Match($Line,'^\s*(\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2})')
 if(!$m.Success){return $null}
 $result=[datetime]::MinValue
 if([datetime]::TryParseExact($m.Groups[1].Value,'yyyy-MM-dd HH:mm:ss',[Globalization.CultureInfo]::InvariantCulture,[Globalization.DateTimeStyles]::None,[ref]$result)){return $result}
 return $null
}

function Read-CbsSnapshot {
 param([string]$Path,[long]$MaxBytes)
 $stream=$null
 try{
  $stream=[IO.File]::Open($Path,[IO.FileMode]::Open,[IO.FileAccess]::Read,([IO.FileShare]::ReadWrite -bor [IO.FileShare]::Delete))
  $length=$stream.Length
  $offset=[Math]::Max([long]0,$length-$MaxBytes)
  if(($offset % 2) -ne 0){$offset++}
  $size=[int]($length-$offset)
  $head=New-Object byte[] ([Math]::Min(4,$length))
  if($head.Length){[void]$stream.Read($head,0,$head.Length)}
  [void]$stream.Seek($offset,[IO.SeekOrigin]::Begin)
  $buffer=New-Object byte[] $size
  $count=0
  while($count -lt $size){
   $n=$stream.Read($buffer,$count,$size-$count)
   if($n -eq 0){break}
   $count+=$n
  }
  $encoding=[Text.Encoding]::UTF8
  if($head.Length -ge 2 -and $head[0] -eq 255 -and $head[1] -eq 254){$encoding=[Text.Encoding]::Unicode}
  elseif($head.Length -ge 2 -and $head[0] -eq 254 -and $head[1] -eq 255){$encoding=[Text.Encoding]::BigEndianUnicode}
  $text=$encoding.GetString($buffer,0,$count).TrimStart([char]0xFEFF)
  # A tail may start inside a line. Never interpret that incomplete first record.
  if($offset -gt 0){$newline=$text.IndexOf("`n");if($newline -ge 0){$text=$text.Substring($newline+1)}else{$text=''}}
  $sha=[Security.Cryptography.SHA256]::Create()
  try{$digest=[BitConverter]::ToString($sha.ComputeHash($buffer,0,$count)).Replace('-','')}finally{$sha.Dispose()}
  return [pscustomobject]@{
   Path=$Path;Success=$true;LengthAtOpen=$length;Offset=$offset;BytesRead=$count
   Truncated=($offset -gt 0);ShortRead=($count -lt $size);SegmentSHA256=$digest
   Encoding=$encoding.WebName;Text=$text;Error=$null
  }
 }catch{
  return [pscustomobject]@{Path=$Path;Success=$false;LengthAtOpen=$null;Offset=0;BytesRead=0;Truncated=$false;ShortRead=$false;SegmentSHA256=$null;Encoding=$null;Text='';Error=$_.Exception.Message}
 }finally{if($stream){$stream.Dispose()}}
}

function Get-CbsComponent([string]$Line){
 $keyPattern='(?i)(?<arch>amd64|x86|arm64|wow64|msil)_(?<name>[a-z0-9_.-]+)_(?<token>[0-9a-f]{16})_(?<version>\d+\.\d+\.\d+\.\d+)_(?<culture>[a-z0-9-]+)_(?<suffix>[0-9a-f]{16})(?<ext>\.manifest)?'
 $m=[regex]::Match($Line,$keyPattern)
 if($m.Success){return [pscustomobject]@{Name=$m.Groups['name'].Value;Version=$m.Groups['version'].Value;Architecture=$m.Groups['arch'].Value;HostArchitecture='';Culture=$m.Groups['culture'].Value;PublicKeyToken=$m.Groups['token'].Value;ComponentType='COMPONENT';PackageIdentity=$null;Keyform=($m.Value -replace '(?i)\.manifest$','');ManifestFile=if($m.Groups['ext'].Success){$m.Value}else{$null}}}
 $packagePattern='(?i)(?<name>[a-z0-9_.-]+)~(?<token>[0-9a-f]{16})~(?<arch>amd64|x86|arm64|wow64|msil)~(?<culture>[a-z0-9-]*)~(?<version>\d+\.\d+\.\d+\.\d+)'
 $m=[regex]::Match($Line,$packagePattern)
 if($m.Success){return [pscustomobject]@{Name=$m.Groups['name'].Value;Version=$m.Groups['version'].Value;Architecture=$m.Groups['arch'].Value;HostArchitecture='';Culture=$m.Groups['culture'].Value;PublicKeyToken=$m.Groups['token'].Value;ComponentType='PACKAGE';PackageIdentity=$m.Value;Keyform=$null;ManifestFile=$null}}
 $m=[regex]::Match($Line,'(?i)(?<name>[a-z0-9_.-]+),\s*version\s+(?<version>\d+\.\d+\.\d+\.\d+)')
 if(!$m.Success){return $null}
 $arch=[regex]::Match($Line,'(?i)\barch\s+(amd64|x86|arm64|wow64|msil)\b')
 $hostGuest=[regex]::Match($Line,'(?i)\barch\s+Host=(amd64|arm64|x86)\s+Guest=(amd64|arm64|x86)\b')
 $culture=[regex]::Match($Line,'(?i)\bculture\s+(?:\[l:\d+\])?["'']?([a-z]{2}-[a-z0-9-]+|neutral)')
 $token=[regex]::Match($Line,'(?i)\bpkt\s*\{\s*l:\d+\s+b:([0-9a-f]{16})\s*\}')
 return [pscustomobject]@{Name=$m.Groups['name'].Value;Version=$m.Groups['version'].Value;Architecture=if($hostGuest.Success){$hostGuest.Groups[2].Value}elseif($arch.Success){$arch.Groups[1].Value}else{''};HostArchitecture=if($hostGuest.Success){$hostGuest.Groups[1].Value}else{''};Culture=if($culture.Success){$culture.Groups[1].Value}else{''};PublicKeyToken=if($token.Success){$token.Groups[1].Value}else{''};ComponentType='COMPONENT';PackageIdentity=$null;Keyform=$null;ManifestFile=$null}
}
function Find-CbsEvidence {
 param([object[]]$Snapshots,[int]$EvidenceLimit=500)
 $records=New-Object 'System.Collections.Generic.List[object]'
 $sourceErrors=New-Object 'System.Collections.Generic.List[object]'
 $seen=New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::Ordinal)
 $uniqueEvidence=0
 $knownLatest=@{}
 foreach($snapshot in $Snapshots){
  if(!$snapshot.Success){continue}
  $lines=[regex]::Split($snapshot.Text,'\r\n|\n|\r')
  for($i=0;$i -lt $lines.Length;$i++){
   $line=$lines[$i]
   $sourceMarker=($line -match '(?i)(?<![0-9a-f])(?:0x)?800f081f\b|\bCBS_E_SOURCE_MISSING\b')
   if($sourceMarker -and $sourceErrors.Count -lt $EvidenceLimit){
    $sourceErrors.Add([pscustomobject]@{Log=Protect-CbsText $snapshot.Path;SegmentLine=$i+1;Timestamp=if(Get-CbsTimestamp $line){(Get-CbsTimestamp $line).ToString('yyyy-MM-dd HH:mm:ss',[Globalization.CultureInfo]::InvariantCulture)}else{$null};Text=Protect-CbsText $line})
   }
   if($line -notmatch '(?i)could not find|cannot find|manifest.{0,60}missing|missing.{0,60}manifest|component marked deleted|failed to resolve'){continue}
   if($line -match '(?i)successfully|\brepaired\b|\brestored\b|\bfixed\s*:'){continue}
   $component=Get-CbsComponent $line
   if(!$component){continue}
   $kind=if($line -match '(?i)component marked deleted'){'COMPONENT_MARKED_DELETED'}elseif($line -match '(?i)could not find|cannot find|manifest.{0,60}missing|missing.{0,60}manifest'){'MISSING_COMPONENT_OR_MANIFEST'}else{'COMPONENT_RESOLUTION_FAILURE'}
   $timestamp=Get-CbsTimestamp $line
   $correlated=$sourceMarker
   if(!$correlated -and $timestamp){
    # Correlation never crosses file boundaries and requires a close timestamp.
    for($j=[Math]::Max(0,$i-3);$j -le [Math]::Min($lines.Length-1,$i+3);$j++){
     if($lines[$j] -notmatch '(?i)(?<![0-9a-f])(?:0x)?800f081f\b|\bCBS_E_SOURCE_MISSING\b'){continue}
     $otherTime=Get-CbsTimestamp $lines[$j]
     if($otherTime -and [Math]::Abs(($timestamp-$otherTime).TotalSeconds) -le 10){$correlated=$true;break}
    }
   }
   if(!$seen.Add($line)){continue}
   $uniqueEvidence++
   $known=($component.Name -ieq 'hvservice.inf-LanguagePack' -and $component.Version -eq '10.0.26100.1' -and $component.Architecture -ieq 'amd64' -and $component.Culture -in @('en-US','de-DE') -and $component.PublicKeyToken -ieq '31bf3856ad364e35')
   $record=[pscustomobject]@{
    Log=Protect-CbsText $snapshot.Path;SegmentLine=$i+1;Timestamp=if($timestamp){$timestamp.ToString('yyyy-MM-dd HH:mm:ss',[Globalization.CultureInfo]::InvariantCulture)}else{$null}
    Kind=$kind;Component=$component.Name;Version=$component.Version
    Architecture=$component.Architecture;HostArchitecture=$component.HostArchitecture;Culture=$component.Culture;PublicKeyToken=$component.PublicKeyToken;ComponentType=$component.ComponentType;PackageIdentity=$component.PackageIdentity
    Keyform=$component.Keyform;ManifestFile=$component.ManifestFile
    SourceMissingCorrelated=$correlated;KnownHvServiceReference=$known
    Text=Protect-CbsText $line
   }
   if($known -and $correlated -and $kind -eq 'MISSING_COMPONENT_OR_MANIFEST'){
    $previous=$knownLatest[$component.Culture]
    if(!$previous -or !$previous.Timestamp -or ($record.Timestamp -and $record.Timestamp -gt $previous.Timestamp)){$knownLatest[$component.Culture]=$record}
   }
   if($records.Count -lt $EvidenceLimit){$records.Add($record)}
  }
 }
 return [pscustomobject]@{Records=@($records.ToArray());KnownPatternEvidence=@($knownLatest.Values|Sort-Object Culture);SourceErrorSamples=@($sourceErrors.ToArray());UniqueComponentEvidence=$uniqueEvidence;EvidenceTruncated=($uniqueEvidence -gt $records.Count)}
}

function Get-CbsGeneralAssessment {
 param([object]$Evidence,[bool]$Complete)
 $sourceCount=@($Evidence.SourceErrorSamples).Count
 $related=@($Evidence.Records|Where-Object {$_.SourceMissingCorrelated})
 $status=if($related.Count){'SOURCE_MISSING_WITH_COMPONENT_EVIDENCE'}elseif($sourceCount){'SOURCE_MISSING_WITHOUT_COMPONENT_IDENTITY'}elseif(@($Evidence.Records).Count){'OTHER_COMPONENT_EVIDENCE'}elseif(!$Complete){'INCONCLUSIVE_LOG_COVERAGE'}else{'NO_MATCH_IN_SCANNED_LOGS'}
 return [pscustomobject]@{Status=$status;RelatedComponents=@($related|Select-Object Component,Version,Architecture,Culture,PublicKeyToken,ComponentType,PackageIdentity -Unique);SourceErrorSamples=$sourceCount;CurrentFailureProven=$false;CausalityProven=$false;RepairAuthorized=$false;Note='Observed log evidence only. Historical records, matching hashes and source-error proximity do not prove current causality or overall Windows health.'}
}
function Get-KnownHvServiceFiles([string]$ManifestDirectory){
 $references=@(
  @{Culture='en-US';Name='amd64_hvservice.inf-languagepack_31bf3856ad364e35_10.0.26100.1_en-us_04431fd75d62922c.manifest';Bytes=159;Hash='C0C25225701E8CC8CD0043096D307F035E33DB81B9FADCF427D4003CC34E4919'},
  @{Culture='de-DE';Name='amd64_hvservice.inf-languagepack_31bf3856ad364e35_10.0.26100.1_de-de_5b5249de6e848667.manifest';Bytes=162;Hash='20EDB4A8F84C992B217B587185FB86397EE69052485892EE74A1FC6745BCDE15'}
 )
 foreach($reference in $references){
  $path=Join-Path $ManifestDirectory $reference.Name
  $state='UNREADABLE';$hash=$null;$size=$null;$errorText=$null
  try{
   $file=Get-Item -LiteralPath $path -ErrorAction Stop
   if($file.PSIsContainer){throw 'Expected a file, found a directory'}
   $size=$file.Length
   $hash=(Get-CbsFileHash -LiteralPath $path -Algorithm SHA256 -ErrorAction Stop).Hash
   $state=if($hash -eq $reference.Hash -and $size -eq $reference.Bytes){'PRESENT_REFERENCE_MATCH'}else{'PRESENT_DIFFERENT_REFERENCE'}
  }catch [System.Management.Automation.ItemNotFoundException]{$state='MISSING'}
  catch{$state='UNREADABLE';$errorText=Protect-CbsText $_.Exception.Message}
  [pscustomobject]@{Culture=$reference.Culture;File=$reference.Name;State=$state;Bytes=$size;SHA256=$hash;ReferenceBytes=$reference.Bytes;ReferenceSHA256=$reference.Hash;Error=$errorText}
 }
}

function Get-CbsPathState([string]$Path,[bool]$ExpectDirectory){
 try{
  $item=Get-Item -LiteralPath $Path -ErrorAction Stop
  if($item.PSIsContainer -ne $ExpectDirectory){return 'UNEXPECTED_PATH_TYPE'}
  return 'PRESENT'
 }catch [System.Management.Automation.ItemNotFoundException]{return 'MISSING'}
 catch{return 'UNREADABLE'}
}
function Get-CbsConclusion {
 param([object[]]$Files,[object[]]$Evidence,[string]$Architecture,[bool]$ManifestRootReadable,[bool]$CoverageComplete)
 if(!$ManifestRootReadable){return 'INCONCLUSIVE_MANIFEST_DIRECTORY'}
 if($Architecture -ne 'AMD64'){return 'OTHER_ARCHITECTURE_REFERENCE_NOT_APPLICABLE'}
 if(@($Files|Where-Object {$_.State -eq 'UNREADABLE'}).Count){return 'INCONCLUSIVE_FILE_ACCESS'}
 if(@($Files|Where-Object {$_.State -eq 'PRESENT_DIFFERENT_REFERENCE'}).Count){return 'REFERENCE_CONTENT_DIFFERS_NOT_PROVEN_CORRUPT'}
 $missing=@($Files|Where-Object {$_.State -eq 'MISSING'})
 $known=@($Evidence|Where-Object {$_.KnownHvServiceReference -and $_.SourceMissingCorrelated -and $_.Kind -eq 'MISSING_COMPONENT_OR_MANIFEST'})
 if(!$missing.Count){
  if($known.Count){return 'KNOWN_REFERENCE_FILES_PRESENT_HISTORICAL_LOG_EVIDENCE'}
  return 'KNOWN_REFERENCE_FILES_PRESENT'
 }
 $supported=@($missing|Where-Object {$language=$_.Culture;@($known|Where-Object {$_.Culture -ieq $language}).Count -gt 0})
 if($missing.Count -eq 2 -and $supported.Count -eq 2){return 'KNOWN_TWO_MISSING_HVSERVICE_MANIFESTS_WITH_LOG_EVIDENCE'}
 if($supported.Count){return 'PARTIAL_KNOWN_MISSING_HVSERVICE_PATTERN'}
 if(!$CoverageComplete){return 'MISSING_REFERENCE_FILES_INCONCLUSIVE_LOG_COVERAGE'}
 return 'MISSING_REFERENCE_FILES_WITHOUT_MATCHING_LOG_EVIDENCE'
}

function Get-WindowsDiagnosisInfo {
 $v=Get-ItemProperty -LiteralPath 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
 $arch=(Get-ItemProperty -LiteralPath 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Environment').PROCESSOR_ARCHITECTURE
 return [pscustomobject]@{
  Edition=$v.EditionID;DisplayVersion=$v.DisplayVersion;Build=$v.CurrentBuild;UBR=$v.UBR
  Architecture=$arch;SystemRoot=$env:SystemRoot;TimeZone=[TimeZoneInfo]::Local.Id
  OriginalRepairHelperVersionMatch=($v.EditionID -eq 'Core' -and $v.DisplayVersion -eq '26H2' -and $v.CurrentBuild -eq '26300' -and $v.UBR -eq 10251 -and $arch -eq 'AMD64')
 }
}

function Invoke-CbsDiagnosis {
 param([string[]]$Paths,[object]$WindowsInfo,[string]$ManifestDirectory,[int]$FileLimit=6,[long]$ReadLimitBytes=16777216,[int]$EvidenceLimit=500)
 $inputs=New-Object 'System.Collections.Generic.List[object]'
 $issues=New-Object 'System.Collections.Generic.List[string]'
 $cabs=New-Object 'System.Collections.Generic.List[string]'
 foreach($path in $Paths){
  try{
   $item=Get-Item -LiteralPath $path -ErrorAction Stop
   if($item.PSIsContainer){
    foreach($cab in Get-ChildItem -LiteralPath $item.FullName -Filter 'CbsPersist*.cab' -File -ErrorAction Stop){$cabs.Add((Protect-CbsText $cab.FullName))}
    foreach($file in Get-ChildItem -LiteralPath $item.FullName -File -ErrorAction Stop){if($file.Name -match '(?i)^CBS\.log$|^CbsPersist.*\.log$'){$inputs.Add($file)}}
   }elseif($item.Extension -ieq '.cab'){$cabs.Add((Protect-CbsText $item.FullName))}
   else{$inputs.Add($item)}
  }catch{$issues.Add((Protect-CbsText ($path+': '+$_.Exception.Message)))}
 }
 $all=@($inputs.ToArray()|Sort-Object FullName -Unique|Sort-Object LastWriteTimeUtc -Descending)
 $selected=@($all|Select-Object -First $FileLimit)
 $snapshots=@(foreach($item in $selected){Read-CbsSnapshot -Path $item.FullName -MaxBytes $ReadLimitBytes})
 $evidence=Find-CbsEvidence -Snapshots $snapshots -EvidenceLimit $EvidenceLimit
 $manifestReadable=$false
 try{$directory=Get-Item -LiteralPath $ManifestDirectory -ErrorAction Stop;$manifestReadable=$directory.PSIsContainer}catch{$issues.Add((Protect-CbsText ('Manifest directory: '+$_.Exception.Message)))}
 $files=@(Get-KnownHvServiceFiles $ManifestDirectory)
 $complete=($selected.Count -gt 0 -and $issues.Count -eq 0 -and $cabs.Count -eq 0 -and $all.Count -le $FileLimit -and @($snapshots|Where-Object {!$_.Success -or $_.Truncated -or $_.ShortRead}).Count -eq 0 -and !$evidence.EvidenceTruncated)
 $conclusion=Get-CbsConclusion -Files $files -Evidence $evidence.KnownPatternEvidence -Architecture $WindowsInfo.Architecture -ManifestRootReadable $manifestReadable -CoverageComplete $complete
 $logs=@($snapshots|ForEach-Object {[pscustomobject]@{Path=Protect-CbsText $_.Path;Success=$_.Success;LengthAtOpen=$_.LengthAtOpen;Offset=$_.Offset;BytesRead=$_.BytesRead;Truncated=$_.Truncated;ShortRead=$_.ShortRead;SegmentSHA256=$_.SegmentSHA256;Encoding=$_.Encoding;Error=Protect-CbsText $_.Error}})
 $other=@($evidence.Records|Where-Object {!$_.KnownHvServiceReference})
 $componentPaths=@(foreach($component in @($evidence.Records|Where-Object {$_.Keyform}|Sort-Object Keyform -Unique)){
  $manifestPath=Join-Path $ManifestDirectory ($component.Keyform+'.manifest')
  $payloadPath=Join-Path (Split-Path $ManifestDirectory -Parent) $component.Keyform
  [pscustomobject]@{Keyform=$component.Keyform;ManifestState=(Get-CbsPathState $manifestPath $false);PayloadDirectoryState=(Get-CbsPathState $payloadPath $true);Note='Presence is a filesystem observation, not an integrity or current-failure verdict.'}
 })
 return [pscustomobject]@{
  SchemaVersion='1.1';CreatedAt=[DateTimeOffset]::Now.ToString('o');Tool='Windows-CBS-Diagnose 1.1'
  Mode='DIAGNOSIS_ONLY';WindowsFilesChanged=$false;RegistryChanged=$false;ServicesChanged=$false;RepairStarted=$false
  Windows=$WindowsInfo;Conclusion=$conclusion;GeneralAssessment=(Get-CbsGeneralAssessment -Evidence $evidence -Complete $complete);KnownReferenceFiles=$files
  Coverage=[pscustomobject]@{Complete=$complete;AvailablePlainLogs=$all.Count;SelectedLogs=$selected.Count;OmittedPlainLogs=[Math]::Max(0,$all.Count-$selected.Count);SkippedCabArchives=@($cabs.ToArray());InputErrors=@($issues.ToArray());EvidenceTruncated=$evidence.EvidenceTruncated;BytesPerLogLimit=$ReadLimitBytes;Note='A missing match in a partial scan does not prove absence. CAB archives are not unpacked automatically.'}
  Logs=$logs;ComponentEvidence=$evidence.Records;UniqueComponentEvidence=$evidence.UniqueComponentEvidence
  KnownHvServiceEvidence=$evidence.KnownPatternEvidence;ComponentPathChecks=$componentPaths;OtherComponentEvidence=$other;SourceMissingErrorSamples=$evidence.SourceErrorSamples
  Limits=@('Log records may be historical; current file state is checked separately.','A different hash is not proof of corruption.','This tool does not verify package state, registry consistency, or overall Windows health.','A version match alone does not authorise a repair or validate repair sources.','No automatic source download, DISM, SFCFix, service restart, or update installation.','SegmentLine refers to the scanned segment, not necessarily the full file.','Log timestamps have no explicit time zone; copied logs may originate elsewhere.','Reports redact user-profile paths and email addresses, but should be reviewed before sharing.')
 }
}

function Get-CbsSafeOutputPath {
 param([string]$Directory,[string]$ProtectedWindowsDirectory=$env:SystemRoot)
 $full=$ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Directory)
 if($full -notmatch '^[a-zA-Z]:\\'){throw 'Reports require a local Windows filesystem path'}
 if([IO.DriveInfo]::new([IO.Path]::GetPathRoot($full)).DriveType -eq [IO.DriveType]::Network){throw 'Network report destinations are not allowed'}
 if(!$ProtectedWindowsDirectory){throw 'Windows directory is unknown; refusing report writes'}
 $windows=[IO.Path]::GetFullPath($ProtectedWindowsDirectory).TrimEnd('\')
 $candidate=[IO.Path]::GetFullPath($full).TrimEnd('\')
 if($candidate.Equals($windows,[StringComparison]::OrdinalIgnoreCase) -or $candidate.StartsWith(($windows+'\'),[StringComparison]::OrdinalIgnoreCase)){throw 'Reports must not be written into the Windows directory'}
 $cursor=Split-Path $full -Parent
 while($cursor){
  if(Test-Path -LiteralPath $cursor){$item=Get-Item -LiteralPath $cursor -Force;if(($item.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0){throw 'Choose a report path without symbolic links or junctions'}}
  $parent=Split-Path $cursor -Parent
  if(!$parent -or $parent -eq $cursor){break}
  $cursor=$parent
 }
 return $full
}
function Write-CbsReport {
 param([object]$Report,[string]$Directory)
 $Directory=Get-CbsSafeOutputPath -Directory $Directory
 if(Test-Path -LiteralPath $Directory){throw 'Output directory already exists. Choose a new directory.'}
 New-Item -ItemType Directory -Path $Directory -ErrorAction Stop|Out-Null
 $Report|ConvertTo-Json -Depth 10|Set-Content -LiteralPath (Join-Path $Directory 'Diagnose.json') -Encoding UTF8
 $lines=New-Object 'System.Collections.Generic.List[string]'
 $lines.Add('Windows CBS diagnosis - no repair performed')
 $lines.Add('General log assessment: '+$Report.GeneralAssessment.Status)
 $lines.Add('HvService reference assessment: '+$Report.Conclusion)
 $lines.Add('Current causality is not proven. No repair is authorized by this report.')
 $lines.Add('Windows: '+$Report.Windows.Edition+' '+$Report.Windows.DisplayVersion+' '+$Report.Windows.Build+'.'+$Report.Windows.UBR+' '+$Report.Windows.Architecture)
 $lines.Add('Original repair helper version match only: '+$Report.Windows.OriginalRepairHelperVersionMatch)
 $lines.Add('Complete log coverage: '+$Report.Coverage.Complete)
 $lines.Add('Component evidence records: '+$Report.UniqueComponentEvidence+'; stored: '+$Report.ComponentEvidence.Count)
 $lines.Add('')
 $lines.Add('CURRENT KNOWN REFERENCE FILES')
 foreach($file in $Report.KnownReferenceFiles){$lines.Add($file.Culture+': '+$file.State+' | '+$file.File);if($file.SHA256){$lines.Add('SHA256: '+$file.SHA256)}}
 $lines.Add('')
 $lines.Add('LOG EVIDENCE (historical records are not proof of a current defect)')
 foreach($record in $Report.ComponentEvidence){
  $lines.Add('['+$record.Kind+'] '+$record.Component+' '+$record.Version+' '+$record.Architecture+' '+$record.Culture+' | 800f081f correlated: '+$record.SourceMissingCorrelated)
  $lines.Add($record.Log+' | segment line '+$record.SegmentLine)
  $lines.Add($record.Text)
 }
 $lines.Add('')
 $lines.Add('')
 $lines.Add('LATEST CONCLUSIVE KNOWN-PATTERN EVIDENCE PER LANGUAGE')
 foreach($record in $Report.KnownHvServiceEvidence){$lines.Add($record.Timestamp+' | '+$record.Culture+' | '+$record.Text)}
 $lines.Add('')
 $lines.Add('CURRENT PATHS FOR EXPLICIT COMPONENT KEYFORMS')
 foreach($item in $Report.ComponentPathChecks){$lines.Add($item.Keyform+' | manifest='+$item.ManifestState+' | payload directory='+$item.PayloadDirectoryState)}
 $lines.Add('COVERAGE AND LIMITS')
 foreach($log in $Report.Logs){$lines.Add($log.Path+' | read='+$log.BytesRead+' | offset='+$log.Offset+' | success='+$log.Success+' | truncated='+$log.Truncated);if($log.Error){$lines.Add($log.Error)}}
 foreach($cab in $Report.Coverage.SkippedCabArchives){$lines.Add('CAB not inspected: '+$cab)}
 foreach($errorText in $Report.Coverage.InputErrors){$lines.Add('Input error: '+$errorText)}
 foreach($limit in $Report.Limits){$lines.Add('- '+$limit)}
 $lines.ToArray()|Set-Content -LiteralPath (Join-Path $Directory 'Diagnose.txt') -Encoding UTF8
 if($Report.ComponentEvidence.Count){$Report.ComponentEvidence|Export-Csv -LiteralPath (Join-Path $Directory 'Befunde.csv') -NoTypeInformation -Encoding UTF8}
}

if($LibraryOnly){return}
try{
 $windows=Get-WindowsDiagnosisInfo
 if(!$LogPath -or !$LogPath.Count){$LogPath=@(Join-Path $env:SystemRoot 'Logs\CBS')}
 if(!$OutputDirectory){$OutputDirectory=Join-Path $PSScriptRoot ('Protokolle\Diagnose_'+(Get-Date -Format yyyyMMdd_HHmmss)+'_'+[guid]::NewGuid().ToString('N').Substring(0,8))}
 $report=Invoke-CbsDiagnosis -Paths $LogPath -WindowsInfo $windows -ManifestDirectory (Join-Path $env:SystemRoot 'WinSxS\Manifests') -FileLimit $MaxLogFiles -ReadLimitBytes ([long]$TailMegabytes*1MB) -EvidenceLimit $MaxEvidence
 Write-CbsReport -Report $report -Directory $OutputDirectory
 Write-Output ('General log assessment: '+$report.GeneralAssessment.Status)
 Write-Output ('HvService reference assessment: '+$report.Conclusion)
 Write-Output ('Reports: '+$OutputDirectory)
 Write-Output 'Diagnosis only. No repair, update, registry or Windows-file change was started.'
 if(!$report.Coverage.Complete){Write-Output 'Log coverage is limited. Read the report before drawing conclusions.'}
 exit 0
}catch{Write-Error $_;exit 1}



