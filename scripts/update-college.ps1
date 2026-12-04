$ErrorActionPreference = 'Stop'
$api = 'https://courseschedule.ru/api'
$week = (Invoke-RestMethod "$api/schedule/weeks" -TimeoutSec 20).currentWeekStart
if ($week -notmatch '^\d{4}-\d{2}-\d{2}$') { throw 'Invalid week' }
$group = [uri]::EscapeDataString('1бд3')
$data = Invoke-RestMethod "$api/groups/$group/schedule?weekStart=$week" -TimeoutSec 20
if ($data.name -ne '1бд3' -or $data.days.Count -ne 6 -or -not $data.days.lessons.subject) {
    throw 'Incomplete group schedule'
}
$snapshot = @{ week = $week; fetched = [DateTimeOffset]::UtcNow.ToString('o'); data = $data }
$json = ConvertTo-Json -InputObject $snapshot -Depth 12 -Compress
$path = Join-Path $PSScriptRoot '../college-week.js'
[IO.File]::WriteAllText($path, "window.collegeWeek = $json;", [Text.UTF8Encoding]::new($false))
