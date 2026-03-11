$ErrorActionPreference = "Stop"
function ResolveFlutter {
  $cmd = Get-Command flutter -ErrorAction SilentlyContinue
  if ($cmd) { return $cmd.Path }
  $candidates = @(
    "C:\src\flutter\bin\flutter.bat",
    "C:\Program Files\Flutter\bin\flutter.bat"
  )
  foreach ($p in $candidates) { if (Test-Path $p) { return $p } }
  throw "Flutter CLI not found in PATH or standard locations."
}
$flutter = ResolveFlutter
$project = "blue_pixels_solutions"
if (-not (Test-Path $project)) { & $flutter create $project --org com.bluepixelsolutions --project-name blue_pixels_solutions }
Set-Location $project
& $flutter pub add firebase_core firebase_auth cloud_firestore firebase_storage flutter_riverpod go_router intl url_launcher image_picker cached_network_image phone_numbers_parser fl_chart freezed_annotation json_annotation
& $flutter pub add --dev build_runner freezed json_serializable
 $tpl = Join-Path (Split-Path -Parent $PSScriptRoot) "templates"
 New-Item -ItemType Directory -Force -Path ".\lib\src\core\constants" | Out-Null
 New-Item -ItemType Directory -Force -Path ".\lib\src\features\properties\domain" | Out-Null
 New-Item -ItemType Directory -Force -Path ".\lib\src\features\properties\data" | Out-Null
 New-Item -ItemType Directory -Force -Path ".\lib\src\features\properties\presentation" | Out-Null
 New-Item -ItemType Directory -Force -Path ".\assets\l10n" | Out-Null
 Copy-Item "$tpl\lib\src\core\constants\vat.dart" ".\lib\src\core\constants\vat.dart" -Force
 Copy-Item "$tpl\lib\src\features\properties\domain\property.dart" ".\lib\src\features\properties\domain\property.dart" -Force
 Copy-Item "$tpl\lib\src\features\properties\data\property_model.dart" ".\lib\src\features\properties\data\property_model.dart" -Force
 Copy-Item "$tpl\lib\src\features\properties\data\firebase_property_repository.dart" ".\lib\src\features\properties\data\firebase_property_repository.dart" -Force
 Copy-Item "$tpl\lib\src\features\properties\domain\property_repository.dart" ".\lib\src\features\properties\domain\property_repository.dart" -Force
 Copy-Item "$tpl\lib\src\features\properties\presentation\property_list_page.dart" ".\lib\src\features\properties\presentation\property_list_page.dart" -Force
 Copy-Item "$tpl\lib\src\app.dart" ".\lib\src\app.dart" -Force
 Copy-Item "$tpl\lib\main.dart" ".\lib\main.dart" -Force
 Copy-Item "$tpl\assets\l10n\app_en.arb" ".\assets\l10n\app_en.arb" -Force
Copy-Item "$tpl\assets\l10n\app_ar.arb" ".\assets\l10n\app_ar.arb" -Force
& $flutter pub get
 Write-Output "Project prepared. Next: configure Firebase and Android SDK in Android Studio, then run: flutter run"
