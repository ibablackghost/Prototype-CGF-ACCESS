$ErrorActionPreference = 'Stop'

Write-Host 'Construction de CGF Access pour le Web...'
flutter pub get
flutter build web --release --no-web-resources-cdn --base-href '/'

Write-Host 'Publication sur Vercel...'
vercel deploy build/web --prod
