# Stack detection (fingerprints -> stack -> commands)

Check root files. Multiple may match (monorepo): treat each package separately.

| File(s) | Stack | Run | Test | Build |
|---|---|---|---|---|
| package.json | Node / JS / TS | `npm run dev` or `npm start` | `npm test` | `npm run build` |
| next.config.* | Next.js | `npm run dev` | `npm test` | `npm run build` |
| vite.config.* | Vite (React/Vue/Svelte) | `npm run dev` | `npm test` | `npm run build` |
| angular.json | Angular | `ng serve` | `ng test` | `ng build` |
| index.html only | Plain HTML/JS | open file / `npx serve` | manual | none |
| requirements.txt, pyproject.toml | Python | `python app.py` / `uvicorn main:app --reload` | `pytest` | n/a |
| manage.py | Django | `python manage.py runserver` | `python manage.py test` | n/a |
| composer.json | PHP / Laravel | `php artisan serve` | `php artisan test` | n/a |
| pom.xml / build.gradle | Java / Kotlin / Spring | `mvn spring-boot:run` / `gradle bootRun` | `mvn test` / `gradle test` | `mvn package` |
| go.mod | Go | `go run .` | `go test ./...` | `go build` |
| *.csproj, *.sln | .NET | `dotnet run` | `dotnet test` | `dotnet build` |
| Gemfile | Ruby / Rails | `rails s` | `rspec` / `rails test` | n/a |
| Cargo.toml | Rust | `cargo run` | `cargo test` | `cargo build` |
| pubspec.yaml | Flutter | `flutter run` | `flutter test` | `flutter build` |
| AndroidManifest.xml | Android | Android Studio / `./gradlew installDebug` | `./gradlew test` | `./gradlew assembleDebug` |
| *.xcodeproj | iOS | Xcode | Xcode tests | Xcode |
| Dockerfile, docker-compose.yml | Containers | `docker compose up` | in container | `docker build` |
| firebase.json | Firebase | `firebase emulators:start` | n/a | `firebase deploy` |
| vercel.json / .vercel | Vercel | `vercel dev` | n/a | `vercel build` |
| supabase/ | Supabase | `supabase start` | n/a | n/a |

Also read: lockfile (package manager), `.env.example` (needed variables), CI config (how the team builds/tests), README (setup quirks).
Confirm versions (`node -v`, `python --version`, package versions) before using version-specific APIs.
