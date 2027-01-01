<#
.SYNOPSIS
    Publishes a Local Combo build and updates repo.json.

.DESCRIPTION
    Runs on GitHub Actions after a successful build. If the version has no release yet,
    it creates one with the plugin zip. It then points repo.json, the file Dalamud reads,
    at that release and pushes it to main. A version that is in repo.json and still has
    its release is left alone. If the release was deleted, it is made again.

.NOTES
    Author: Offskee
    AI assistance: written with help from Claude (Anthropic)
    Date: 2027-01-01
    Prerequisites: GitHub Actions runner with gh and git. VERSION, ZIP, MANIFEST and
                   GH_TOKEN are set by .github/workflows/release.yml
#>

$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true

$Repo     = 'Offskee/LocalCombo'
$Branch   = 'main'
$FeedFile = 'repo.json'

$version = $env:VERSION
$tag     = "v$version"
$link    = "https://github.com/$Repo/releases/download/$tag/LocalCombo.zip"

$published = $null
if (Test-Path $FeedFile) {
    $published = @(Get-Content $FeedFile -Raw | ConvertFrom-Json)[0].AssemblyVersion
}

$tags = @(gh release list --repo $Repo --limit 200 --json tagName --jq '.[].tagName')

if ($published -eq $version -and $tags -contains $tag) {
    Write-Host "$version is already published. Raise <Version> to release a new build."
}
else {
    $manifest = Get-Content $env:MANIFEST -Raw | ConvertFrom-Json -AsHashtable

    if ($tags -notcontains $tag) {
        Copy-Item $env:ZIP LocalCombo.zip
        Set-Content notes.txt $manifest.Changelog
        gh release create $tag LocalCombo.zip --repo $Repo --target $env:GITHUB_SHA --title "Local Combo $version" --notes-file notes.txt
        Remove-Item LocalCombo.zip, notes.txt
    }

    $manifest.DownloadLinkInstall = $link
    $manifest.DownloadLinkUpdate  = $link
    $manifest.DownloadLinkTesting = $link
    $manifest.IsHide              = $false
    $manifest.IsTestingExclusive  = $false
    $manifest.LastUpdate          = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()

    ConvertTo-Json -InputObject @($manifest) -Depth 10 | Set-Content $FeedFile -Encoding utf8NoBOM

    git config user.name 'github-actions[bot]'
    git config user.email '41898282+github-actions[bot]@users.noreply.github.com'
    git add $FeedFile
    git commit -m "Point repo.json at $version"
    git pull --rebase origin $Branch
    git push origin "HEAD:$Branch"
}
