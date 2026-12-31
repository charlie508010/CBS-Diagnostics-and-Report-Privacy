# Creates redacted copies of CBS diagnostic reports. Originals are never modified.
[CmdletBinding()]
param(
 [string]$ReportDirectory,
 [string]$OutputDirectory,
 [string[]]$AdditionalSensitiveText=@(),
 [switch]$LibraryOnly
)
$ErrorActionPreference='Stop'
Import-Module (Join-Path $PSHOME 'Modules\Microsoft.PowerShell.Utility\Microsoft.PowerShell.Utility.psd1') -ErrorAction Stop
$script:PrivacyCounts=@{}
$script:PrivacyNames=@()
$script:TechnicalVersions=New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::Ordinal)

function Initialize-PrivacyContext([string[]]$Additional){
 $script:PrivacyCounts=@{}
 $script:TechnicalVersions=New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::Ordinal)
 $names=@($env:USERNAME,$env:COMPUTERNAME,$env:USERDOMAIN,$env:USERDNSDOMAIN)+@($Additional)
 $script:PrivacyNames=@($names|Where-Object {$_ -and $_.Length -ge 3 -and $_ -notin @('WORKGROUP','Windows','Microsoft')}|Sort-Object Length -Descending -Unique)
}
function Add-PrivacyCount([string]$Kind){
 if(!$script:PrivacyCounts.ContainsKey($Kind)){$script:PrivacyCounts[$Kind]=0}
 $script:PrivacyCounts[$Kind]++
}
function Replace-PrivatePattern([string]$Text,[string]$Pattern,[string]$Replacement,[string]$Kind){
 $evaluator=[Text.RegularExpressions.MatchEvaluator]{param($match) Add-PrivacyCount $Kind; return $match.Result($Replacement)}
 return [regex]::Replace($Text,$Pattern,$evaluator)
}
function Register-TechnicalVersions([string]$Text){
 foreach($m in [regex]::Matches($Text,'(?i)\bversion\s*[=:]?\s*["'']?(\d+\.\d+\.\d+\.\d+)|_(\d+\.\d+\.\d+\.\d+)_')){
  $version=if($m.Groups[1].Success){$m.Groups[1].Value}else{$m.Groups[2].Value}
  [void]$script:TechnicalVersions.Add($version)
 }
}
function Register-VersionFields($Value){
 if($null -eq $Value){return}
 if($Value -is [string]){Register-TechnicalVersions $Value;return}
 if($Value -is [System.Collections.IEnumerable] -and $Value -isnot [System.Collections.IDictionary]){
  foreach($entry in $Value){Register-VersionFields $entry};return
 }
 if($Value -is [pscustomobject]){
  foreach($property in $Value.PSObject.Properties){
   if($property.Name -match '^(Version|FileVersion|ProductVersion)$' -and [string]$property.Value -match '^\d+\.\d+\.\d+\.\d+$'){[void]$script:TechnicalVersions.Add([string]$property.Value)}
   Register-VersionFields $property.Value
  }
 }
}
function Protect-ReportText([AllowEmptyString()][string]$Text){
 if($null -eq $Text){return ''}
 $s=$Text
 $s=Replace-PrivatePattern $s '(?i)\bhttps?://[^\s<>"'']+' '<URL>' 'URL'
 $s=Replace-PrivatePattern $s '(?i)([a-z]:[\\/](?:Users|Documents and Settings)[\\/])[^\\/\s"''<>]+' '${1}<USER>' 'UserProfile'
 $s=Replace-PrivatePattern $s '(?i)(?<![\w.+-])[a-z0-9._%+-]+@[a-z0-9.-]+\.[a-z]{2,}(?![\w.-])' '<EMAIL>' 'Email'
 $s=Replace-PrivatePattern $s '(?i)\bS-\d-\d+(?:-\d+){1,15}\b' '<SID>' 'SID'
 $s=Replace-PrivatePattern $s '(?i)(?<![0-9a-f])(?:[0-9a-f]{2}[:-]){5}[0-9a-f]{2}(?![0-9a-f])' '<MAC>' 'MAC'
 $s=Replace-PrivatePattern $s '(?i)\\\\(?![?.]\\)[^\\/\s"''<>]+[\\/][^\r\n\t"''<>|]*' '<NETWORK_PATH>' 'NetworkPath'
 $s=Replace-PrivatePattern $s '(?i)\b(Bearer)\s+[a-z0-9._~+/-]+=*' '${1} <TOKEN>' 'Token'
 $s=Replace-PrivatePattern $s '(?i)(\b(?:password|passwd|secret|access_token|refresh_token|api[_-]?key)\s*[:=]\s*)(?!<)[^\s,;"'']+' '${1}<SECRET>' 'Secret'
 foreach($name in $script:PrivacyNames){
  $pattern='(?i)(?<![\p{L}\p{N}_])'+[regex]::Escape($name)+'(?![\p{L}\p{N}_])'
  $s=Replace-PrivatePattern $s $pattern '<PRIVATE>' 'LocalIdentityOrCustomText'
 }
 $ipEvaluator=[Text.RegularExpressions.MatchEvaluator]{param($match)
  if($script:TechnicalVersions.Contains($match.Value)){return $match.Value}
  $parsed=$null
  if([Net.IPAddress]::TryParse($match.Value,[ref]$parsed)){Add-PrivacyCount 'IP';return '<IP>'}
  return $match.Value
 }
 $s=[regex]::Replace($s,'(?<![\d.])(?:\d{1,3}\.){3}\d{1,3}(?![\d.])',$ipEvaluator)
 $v6Evaluator=[Text.RegularExpressions.MatchEvaluator]{param($match)
  $parsed=$null
  if([Net.IPAddress]::TryParse($match.Value,[ref]$parsed) -and $parsed.AddressFamily -eq [Net.Sockets.AddressFamily]::InterNetworkV6){Add-PrivacyCount 'IP';return '<IP>'}
  return $match.Value
 }
 $s=[regex]::Replace($s,'(?i)(?<![\w:])(?:[0-9a-f]{0,4}:){2,}[0-9a-f]{0,4}(?:%[a-z0-9_.-]+)?(?![\w:])',$v6Evaluator)
 $s=Replace-PrivatePattern $s '(?im)(\b(?:UserName|ComputerName|HostName|MachineName|UserDomain)\s*[:=]\s*)(?!<)[^\r\n,;|]+' '${1}<PRIVATE>' 'NamedIdentityField'
 return $s
}
function Protect-ReportValue($Value,[string]$Field=''){
 if($null -eq $Value){return $null}
 if($Value -is [string]){
  if($Field -match '^(Password|Passwd|Secret|AccessToken|Access_Token|RefreshToken|Refresh_Token|ApiKey|Api_Key|Token|Authorization)$'){
   if($Value -and $Value -ne '<SECRET>'){Add-PrivacyCount 'SecretField'}
   return '<SECRET>'
  }
  if($Field -match '^(UserName|User|ComputerName|Computer|HostName|Host|MachineName|Domain|UserDomain|AccountName|SID)$'){
   if($Value -and $Value -ne '<PRIVATE>'){Add-PrivacyCount 'IdentityField'}
   return '<PRIVATE>'
  }
  if($Field -match '^(Version|FileVersion|ProductVersion)$' -and $Value -match '^\d+\.\d+\.\d+\.\d+$'){return $Value}
  return Protect-ReportText $Value
 }
 if($Value -is [pscustomobject]){
  $result=[ordered]@{}
  foreach($property in $Value.PSObject.Properties){$result[$property.Name]=Protect-ReportValue $property.Value $property.Name}
  return [pscustomobject]$result
 }
 if($Value -is [System.Collections.IEnumerable] -and $Value -isnot [string]){
  $result=@(foreach($entry in $Value){Protect-ReportValue $entry $Field})
  return ,$result
 }
 return $Value
}
function Assert-LocalPrivacyPath([string]$Path){
 $full=$ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Path)
 if($full -notmatch '^[a-zA-Z]:\\'){throw 'Use a local Windows folder.'}
 if([IO.DriveInfo]::new([IO.Path]::GetPathRoot($full)).DriveType -eq [IO.DriveType]::Network){throw 'Network destinations are not allowed.'}
 $windows=[IO.Path]::GetFullPath($env:SystemRoot).TrimEnd('\')
 if($full.TrimEnd('\').Equals($windows,[StringComparison]::OrdinalIgnoreCase) -or $full.StartsWith($windows+'\',[StringComparison]::OrdinalIgnoreCase)){throw 'Choose a folder outside Windows.'}
 $cursor=$full
 while($cursor){
  if(Test-Path -LiteralPath $cursor){$item=Get-Item -LiteralPath $cursor -Force;if(($item.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0){throw 'Choose a path without junctions or symbolic links.'}}
  $parent=Split-Path $cursor -Parent;if(!$parent -or $parent -eq $cursor){break};$cursor=$parent
 }
 return [IO.Path]::GetFullPath($full)
}
if($LibraryOnly){return}
try{
 if(!$ReportDirectory){$ReportDirectory=(Read-Host 'Paste the diagnostic report folder containing Diagnose.txt/Diagnose.json').Trim().Trim('"')}
 $inputFolder=Assert-LocalPrivacyPath $ReportDirectory
 if(!(Test-Path -LiteralPath $inputFolder -PathType Container)){throw 'Report folder not found.'}
 if(!$OutputDirectory){$OutputDirectory=Join-Path $inputFolder ('Bereinigt_'+(Get-Date -Format yyyyMMdd_HHmmss)+'_'+[guid]::NewGuid().ToString('N').Substring(0,8))}
 $outputFolder=Assert-LocalPrivacyPath $OutputDirectory
 if(Test-Path -LiteralPath $outputFolder){throw 'Output folder already exists. Nothing was overwritten.'}
 Initialize-PrivacyContext $AdditionalSensitiveText
 $allowed=@('Diagnose.txt','Diagnose.json','Befunde.csv')
 $inputs=@{}
 $hashes=@{}
 $objects=@{}
 foreach($name in $allowed){
  $path=Join-Path $inputFolder $name
  if(!(Test-Path -LiteralPath $path -PathType Leaf)){continue}
  $file=Get-Item -LiteralPath $path -Force
  if(($file.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0){throw 'Linked input files are not allowed.'}
  if($file.Length -gt 33554432){throw 'Report exceeds the 32 MiB per-file limit.'}
  $hashes[$name]=(Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash
  $inputs[$name]=[IO.File]::ReadAllText($path)
  if((Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash -ne $hashes[$name]){throw 'An input changed while reading. Try again with stable reports.'}
  Register-TechnicalVersions $inputs[$name]
  if($name -eq 'Diagnose.json'){$objects[$name]=$inputs[$name]|ConvertFrom-Json;Register-VersionFields $objects[$name]}
  if($name -eq 'Befunde.csv'){$objects[$name]=@($inputs[$name]|ConvertFrom-Csv);Register-VersionFields $objects[$name]}
 }
 if(!$inputs.Count){throw 'No Diagnose.txt, Diagnose.json or Befunde.csv files found.'}
 $outputs=@{}
 foreach($name in $allowed){
  if(!$inputs.ContainsKey($name)){continue}
  if($name -eq 'Diagnose.json'){
   $cleanObject=Protect-ReportValue $objects[$name]
   $outputs[$name]=$cleanObject|ConvertTo-Json -Depth 30
   $roundtrip=$outputs[$name]|ConvertFrom-Json
   $again=Protect-ReportValue $roundtrip|ConvertTo-Json -Depth 30
   if($again -cne $outputs[$name]){throw 'Privacy recheck failed for JSON. No copies written.'}
  }elseif($name -eq 'Befunde.csv'){
   $rows=@(foreach($row in $objects[$name]){Protect-ReportValue $row})
   $outputs[$name]=(@($rows|ConvertTo-Csv -NoTypeInformation) -join "`r`n")+"`r`n"
   $againRows=@($outputs[$name]|ConvertFrom-Csv|ForEach-Object {Protect-ReportValue $_})
   $again=(@($againRows|ConvertTo-Csv -NoTypeInformation) -join "`r`n")+"`r`n"
   if($again -cne $outputs[$name]){throw 'Privacy recheck failed for CSV. No copies written.'}
  }else{
   $outputs[$name]=Protect-ReportText $inputs[$name]
   if((Protect-ReportText $outputs[$name]) -cne $outputs[$name]){throw 'Privacy recheck failed for text. No copies written.'}
  }
 }
 foreach($name in $hashes.Keys){if((Get-FileHash -LiteralPath (Join-Path $inputFolder $name) -Algorithm SHA256).Hash -ne $hashes[$name]){throw 'Original report changed during processing. No copies written.'}}
 [void](New-Item -ItemType Directory -Path $outputFolder -ErrorAction Stop)
 foreach($name in $outputs.Keys){[IO.File]::WriteAllText((Join-Path $outputFolder $name),$outputs[$name],[Text.UTF8Encoding]::new($true))}
 $summary=[pscustomobject]@{
  Tool='CBS report privacy filter 1.0';OriginalReportsChanged=$false;CopiedFiles=@($outputs.Keys|Sort-Object)
  ReplacementsByCategory=$script:PrivacyCounts;RecognizedPatternsRecheck='PASS'
  Warning='Automatic filtering cannot guarantee complete anonymization. Review copies before sharing. Names from another PC, organisations, serial numbers, telephone numbers, free text, and private folder names may remain. Technical component versions, hashes, timestamps and Windows build data are intentionally retained. An address identical to a recognized component version may remain.'
 }
 $summary|ConvertTo-Json -Depth 6|Set-Content -LiteralPath (Join-Path $outputFolder 'Privacy-Check.json') -Encoding UTF8
 Write-Output ('Clean copies: '+$outputFolder)
 Write-Output 'Original reports unchanged. Share only reviewed copies from the new folder.'
 exit 0
}catch{Write-Error $_;exit 1}