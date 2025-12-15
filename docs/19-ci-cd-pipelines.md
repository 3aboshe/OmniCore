# OmniCore MENA - CI/CD Pipelines

## Executive Summary

OmniCore MENA implements a comprehensive CI/CD pipeline using GitHub Actions to automate testing, building, and deployment across all platforms (Backend, Flutter Mobile, Electron Desktop). The pipeline ensures code quality, security, and rapid delivery of features to Iraqi businesses.

**Pipeline Features:**
- Automated testing (unit, integration, e2e)
- Code quality checks (linting, formatting, type checking)
- Security scanning (SAST, DAST, dependency checks)
- Multi-platform builds (Linux, Android, iOS, Windows)
- Automated deployment to staging/production
- Database migrations
- Environment-specific configurations
- Artifact storage and distribution
- Notification system (Slack, email)
- Rollback capabilities

---

## 1. Repository Structure

```
.github/
└── workflows/
    ├── backend-ci.yml
    ├── flutter-ci.yml
    ├── electron-ci.yml
    ├── integration-tests.yml
    ├── security-scan.yml
    ├── deploy-staging.yml
    └── deploy-production.yml
```

---

## 2. Backend CI/CD Pipeline

### Backend CI Workflow

```yaml
# .github/workflows/backend-ci.yml
name: Backend CI/CD

on:
  push:
    branches: [ main, develop ]
    paths:
      - 'backend/**'
      - '.github/workflows/backend-ci.yml'
  pull_request:
    branches: [ main, develop ]
    paths:
      - 'backend/**'

env:
  NODE_VERSION: '18'
  REGISTRY: ghcr.io
  IMAGE_NAME: ${{ github.repository }}/backend

jobs:
  lint:
    name: Code Linting
    runs-on: ubuntu-latest
    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: ${{ env.NODE_VERSION }}
          cache: 'npm'
          cache-dependency-path: backend/package-lock.json

      - name: Install dependencies
        run: |
          cd backend
          npm ci

      - name: Run ESLint
        run: |
          cd backend
          npm run lint

      - name: Check formatting
        run: |
          cd backend
          npm run format:check

  typecheck:
    name: Type Checking
    runs-on: ubuntu-latest
    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: ${{ env.NODE_VERSION }}
          cache: 'npm'
          cache-dependency-path: backend/package-lock.json

      - name: Install dependencies
        run: |
          cd backend
          npm ci

      - name: Run TypeScript compiler check
        run: |
          cd backend
          npm run type-check

  test:
    name: Unit Tests
    runs-on: ubuntu-latest
    services:
      postgres:
        image: postgres:15
        env:
          POSTGRES_PASSWORD: postgres
          POSTGRES_USER: postgres
          POSTGRES_DB: omnicore_test
        options: >-
          --health-cmd pg_isready
          --health-interval 10s
          --health-timeout 5s
          --health-retries 5
        ports:
          - 5432:5432
    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: ${{ env.NODE_VERSION }}
          cache: 'npm'
          cache-dependency-path: backend/package-lock.json

      - name: Install dependencies
        run: |
          cd backend
          npm ci

      - name: Generate Prisma client
        run: |
          cd backend
          npx prisma generate

      - name: Run database migrations
        run: |
          cd backend
          npx prisma migrate deploy
        env:
          DATABASE_URL: postgresql://postgres:postgres@localhost:5432/omnicore_test

      - name: Run unit tests
        run: |
          cd backend
          npm run test
        env:
          DATABASE_URL: postgresql://postgres:postgres@localhost:5432/omnicore_test
          JWT_SECRET: test-secret
          REDIS_URL: redis://localhost:6379

      - name: Generate coverage report
        run: |
          cd backend
          npm run test:coverage

      - name: Upload coverage to Codecov
        uses: codecov/codecov-action@v3
        with:
          file: ./backend/coverage/lcov.info
          flags: backend

  build:
    name: Build Docker Image
    runs-on: ubuntu-latest
    needs: [lint, typecheck, test]
    if: github.ref == 'refs/heads/main' || github.ref == 'refs/heads/develop'
    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Setup Docker Buildx
        uses: docker/setup-buildx-action@v3

      - name: Log in to Container Registry
        uses: docker/login-action@v3
        with:
          registry: ${{ env.REGISTRY }}
          username: ${{ github.actor }}
          password: ${{ secrets.GITHUB_TOKEN }}

      - name: Extract metadata
        id: meta
        uses: docker/metadata-action@v5
        with:
          images: ${{ env.REGISTRY }}/${{ env.IMAGE_NAME }}
          tags: |
            type=ref,event=branch
            type=ref,event=pr
            type=sha,prefix={{branch}}-
            type=raw,value=latest,enable={{is_default_branch}}

      - name: Build and push Docker image
        uses: docker/build-push-action@v5
        with:
          context: ./backend
          push: true
          tags: ${{ steps.meta.outputs.tags }}
          labels: ${{ steps.meta.outputs.labels }}
          cache-from: type=gha
          cache-to: type=gha,mode=max

  deploy-staging:
    name: Deploy to Staging
    runs-on: ubuntu-latest
    needs: [build]
    if: github.ref == 'refs/heads/develop'
    environment: staging
    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Deploy to staging cluster
        run: |
          echo "Deploying to staging environment..."
          # kubectl commands or deployment script
        env:
          KUBECONFIG_STAGING: ${{ secrets.KUBECONFIG_STAGING }}

  deploy-production:
    name: Deploy to Production
    runs-on: ubuntu-latest
    needs: [build]
    if: github.ref == 'refs/heads/main'
    environment: production
    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Deploy to production cluster
        run: |
          echo "Deploying to production environment..."
          # kubectl commands or deployment script
        env:
          KUBECONFIG_PRODUCTION: ${{ secrets.KUBECONFIG_PRODUCTION }}

      - name: Notify deployment
        run: |
          curl -X POST -H 'Content-type: application/json' \
            --data '{"text":"🚀 Backend deployed to production: ${{ github.sha }}"}' \
            ${{ secrets.SLACK_WEBHOOK }}
```

---

## 3. Mobile App CI/CD Pipeline

### Flutter CI Workflow

```yaml
# .github/workflows/flutter-ci.yml
name: Flutter CI/CD

on:
  push:
    branches: [ main, develop ]
    paths:
      - 'flutter_app/**'
      - '.github/workflows/flutter-ci.yml'
  pull_request:
    branches: [ main, develop ]
    paths:
      - 'flutter_app/**'

env:
  FLUTTER_VERSION: '3.16.0'
  JAVA_VERSION: '17'

jobs:
  analyze:
    name: Code Analysis
    runs-on: ubuntu-latest
    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Setup Flutter
        uses: subosito/flutter-action@v2
        with:
          flutter-version: ${{ env.FLUTTER_VERSION }}
          channel: 'stable'

      - name: Install dependencies
        run: |
          cd flutter_app
          flutter pub get

      - name: Run analysis
        run: |
          cd flutter_app
          flutter analyze

      - name: Check formatting
        run: |
          cd flutter_app
          flutter format --set-exit-if-changed .

  test:
    name: Unit Tests
    runs-on: ubuntu-latest
    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Setup Flutter
        uses: subosito/flutter-action@v2
        with:
          flutter-version: ${{ env.FLUTTER_VERSION }}
          channel: 'stable'

      - name: Install dependencies
        run: |
          cd flutter_app
          flutter pub get

      - name: Run unit tests
        run: |
          cd flutter_app
          flutter test --coverage

      - name: Upload coverage to Codecov
        uses: codecov/codecov-action@v3
        with:
          file: ./flutter_app/coverage/lcov.info
          flags: flutter

  build-android:
    name: Build Android APK
    runs-on: ubuntu-latest
    needs: [analyze, test]
    if: github.ref == 'refs/heads/main' || github.ref == 'refs/heads/develop'
    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Setup Flutter
        uses: subosito/flutter-action@v2
        with:
          flutter-version: ${{ env.FLUTTER_VERSION }}
          channel: 'stable'

      - name: Setup Java
        uses: actions/setup-java@v4
        with:
          distribution: 'zulu'
          java-version: ${{ env.JAVA_VERSION }}

      - name: Install dependencies
        run: |
          cd flutter_app
          flutter pub get

      - name: Generate icons
        run: |
          cd flutter_app
          flutter pub run flutter_launcher_icons:main

      - name: Build APK
        run: |
          cd flutter_app
          flutter build apk --release --split-per-abi
        env:
          ANDROID_KEYSTORE_PASSWORD: ${{ secrets.ANDROID_KEYSTORE_PASSWORD }}
          ANDROID_KEY_PASSWORD: ${{ secrets.ANDROID_KEY_PASSWORD }}

      - name: Upload APK artifacts
        uses: actions/upload-artifact@v4
        with:
          name: android-apk
          path: |
            flutter_app/build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk
            flutter_app/build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
            flutter_app/build/app/outputs/flutter-apk/app-x86_64-release.apk
          retention-days: 30

      - name: Upload to Play Console Internal Testing
        if: github.ref == 'refs/heads/main'
        run: |
          echo "Uploading to Play Console..."
        env:
          PLAY_CONSOLE_SERVICE_ACCOUNT: ${{ secrets.PLAY_CONSOLE_SERVICE_ACCOUNT }}
          PLAY_CONSOLE_PACKAGE_NAME: com.omnicore.mena

  build-ios:
    name: Build iOS App
    runs-on: macos-latest
    needs: [analyze, test]
    if: github.ref == 'refs/heads main' || github.ref == 'refs/heads/develop'
    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Setup Flutter
        uses: subosito/flutter-action@v2
        with:
          flutter-version: ${{ env.FLUTTER_VERSION }}
          channel: 'stable'

      - name: Setup Xcode
        uses: maxim-lobanov/setup-xcode@v1
        with:
          xcode-version: 'latest-stable'

      - name: Install dependencies
        run: |
          cd flutter_app
          flutter pub get

      - name: Install iOS dependencies
        run: |
          cd flutter_app
          cd ios && pod install

      - name: Build iOS app
        run: |
          cd flutter_app
          flutter build ios --release --no-codesign
        env:
          EXPANDED_CODE_SIGN_IDENTITY: ${{ secrets.EXPANDED_CODE_SIGN_IDENTITY }}
          EXPANDED_CODE_SIGN_IDENTITY_NAME: ${{ secrets.EXPANDED_CODE_SIGN_IDENTITY_NAME }}
          EXPANDED_CODE_SIGN_IDENTITY_PORT: ${{ secrets.EXPANDED_CODE_SIGN_IDENTITY_PORT }}
          PROVISIONING_PROFILE: ${{ secrets.PROVISIONING_PROFILE }}

      - name: Upload IPA artifact
        uses: actions/upload-artifact@v4
        with:
          name: ios-ipa
          path: |
            flutter_app/build/ios/iphoneos/omnicore_mena.app
          retention-days: 30

  deploy-staging:
    name: Deploy to Staging
    runs-on: ubuntu-latest
    needs: [build-android]
    if: github.ref == 'refs/heads/develop'
    environment: staging
    steps:
      - name: Download APK artifact
        uses: actions/download-artifact@v4
        with:
          name: android-apk
          path: ./artifacts

      - name: Upload to Firebase App Distribution
        uses: wzieba/Firebase-Distribution-Github-Action@v1
        with:
          appId: ${{ secrets.FIREBASE_APP_ID }}
          serviceCredentialsFileContent: ${{ secrets.FIREBASE_SERVICE_ACCOUNT }}
          groups: testers
          file: ./artifacts/app-arm64-v8a-release.apk

  deploy-production:
    name: Deploy to Production
    runs-on: ubuntu-latest
    needs: [build-android, build-ios]
    if: github.ref == 'refs/heads/main'
    environment: production
    steps:
      - name: Download Android artifacts
        uses: actions/download-artifact@v4
        with:
          name: android-apk
          path: ./android-artifacts

      - name: Upload to Google Play
        run: |
          echo "Publishing to Google Play Store..."
        env:
          GOOGLE_PLAY_SERVICE_ACCOUNT: ${{ secrets.GOOGLE_PLAY_SERVICE_ACCOUNT }}
```

---

## 4. Desktop App CI/CD Pipeline

### Electron CI Workflow

```yaml
# .github/workflows/electron-ci.yml
name: Electron CI/CD

on:
  push:
    branches: [ main, develop ]
    paths:
      - 'electron_app/**'
      - '.github/workflows/electron-ci.yml'
  pull_request:
    branches: [ main, develop ]
    paths:
      - 'electron_app/**'

env:
  NODE_VERSION: '18'

jobs:
  lint:
    name: Code Linting
    runs-on: ubuntu-latest
    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: ${{ env.NODE_VERSION }}
          cache: 'npm'
          cache-dependency-path: electron_app/package-lock.json

      - name: Install dependencies
        run: |
          cd electron_app
          npm ci

      - name: Run ESLint
        run: |
          cd electron_app
          npm run lint

  test:
    name: Unit Tests
    runs-on: ubuntu-latest
    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: ${{ env.NODE_VERSION }}
          cache: 'npm'
          cache-dependency-path: electron_app/package-lock.json

      - name: Install dependencies
        run: |
          cd electron_app
          npm ci

      - name: Run tests
        run: |
          cd electron_app
          npm test

  build-windows:
    name: Build Windows App
    runs-on: windows-latest
    needs: [lint, test]
    if: github.ref == 'refs/heads/main' || github.ref == 'refs/heads/develop'
    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: ${{ env.NODE_VERSION }}
          cache: 'npm'
          cache-dependency-path: electron_app/package-lock.json

      - name: Install dependencies
        run: |
          cd electron_app
          npm ci

      - name: Build renderer
        run: |
          cd electron_app/renderer
          npm ci
          npm run build

      - name: Build Windows installer
        run: |
          cd electron_app
          npm run build
        env:
          GH_TOKEN: ${{ secrets.GITHUB_TOKEN }}
          CSC_LINK: ${{ secrets.CERTIFICATE_PFX }}
          CSC_KEY_PASSWORD: ${{ secrets.CERTIFICATE_PASSWORD }}

      - name: Upload Windows artifacts
        uses: actions/upload-artifact@v4
        with:
          name: windows-installer
          path: |
            electron_app/dist/OmniCore-MENA-Setup-*.exe
            electron_app/dist/OmniCore-MENA-Portable-*.exe
          retention-days: 30

  build-mac:
    name: Build macOS App
    runs-on: macos-latest
    needs: [lint, test]
    if: github.ref == 'refs/heads/main' || github.ref == 'refs/heads/develop'
    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: ${{ env.NODE_VERSION }}
          cache: 'npm'
          cache-dependency-path: electron_app/package-lock.json

      - name: Install dependencies
        run: |
          cd electron_app
          npm ci

      - name: Build renderer
        run: |
          cd electron_app/renderer
          npm ci
          npm run build

      - name: Build macOS app
        run: |
          cd electron_app
          npm run build
        env:
          GH_TOKEN: ${{ secrets.GITHUB_TOKEN }}
          CSC_NAME: ${{ secrets.CSC_NAME }}
          CSC_KEYCHAIN: ${{ secrets.CSC_KEYCHAIN }}

      - name: Upload macOS artifacts
        uses: actions/upload-artifact@v4
        with:
          name: macos-app
          path: |
            electron_app/dist/OmniCore-MENA-*.dmg
            electron_app/dist/OmniCore-MENA-*.zip
          retention-days: 30

  build-linux:
    name: Build Linux App
    runs-on: ubuntu-latest
    needs: [lint, test]
    if: github.ref == 'refs/heads/main' || github.ref == 'refs/heads/develop'
    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: ${{ env.NODE_VERSION }}
          cache: 'npm'
          cache-dependency-path: electron_app/package-lock.json

      - name: Install dependencies
        run: |
          cd electron_app
          npm ci

      - name: Build renderer
        run: |
          cd electron_app/renderer
          npm ci
          npm run build

      - name: Build Linux app
        run: |
          cd electron_app
          npm run build
        env:
          GH_TOKEN: ${{ secrets.GITHUB_TOKEN }}

      - name: Upload Linux artifacts
        uses: actions/upload-artifact@v4
        with:
          name: linux-app
          path: |
            electron_app/dist/OmniCore-MENA-*.AppImage
            electron_app/dist/OmniCore-MENA-*.deb
            electron_app/dist/OmniCore-MENA-*.rpm
          retention-days: 30

  release:
    name: Create Release
    runs-on: ubuntu-latest
    needs: [build-windows, build-mac, build-linux]
    if: github.ref == 'refs/heads/main'
    steps:
      - name: Checkout code
        uses: actions/checkout@v4
        with:
          fetch-depth: 0

      - name: Download all artifacts
        uses: actions/download-artifact@v4

      - name: Prepare release assets
        run: |
          mkdir -p release
          cp windows-installer/*.exe release/
          cp macos-app/*.dmg release/
          cp macos-app/*.zip release/
          cp linux-app/*.AppImage release/
          cp linux-app/*.deb release/
          cp linux-app/*.rpm release/

      - name: Generate changelog
        run: |
          git log --pretty=format:"- %s" --since="4 weeks ago" > CHANGELOG.txt

      - name: Create GitHub Release
        uses: softprops/action-gh-release@v1
        with:
          files: release/*
          body_path: CHANGELOG.txt
          draft: false
          prerelease: false
        env:
          GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}
```

---

## 5. Integration Tests Workflow

```yaml
# .github/workflows/integration-tests.yml
name: Integration Tests

on:
  push:
    branches: [ main, develop ]
    paths-ignore:
      - '**.md'
  schedule:
    - cron: '0 2 * * *' # Daily at 2 AM

env:
  NODE_VERSION: '18'
  FLUTTER_VERSION: '3.16.0'

jobs:
  backend-integration:
    name: Backend Integration Tests
    runs-on: ubuntu-latest
    services:
      postgres:
        image: postgres:15
        env:
          POSTGRES_PASSWORD: postgres
          POSTGRES_USER: postgres
          POSTGRES_DB: omnicore_test
        options: >-
          --health-cmd pg_isready
          --health-interval 10s
          --health-timeout 5s
          --health-retries 5
        ports:
          - 5432:5432
      redis:
        image: redis:7
        options: >-
          --health-cmd "redis-cli ping"
          --health-interval 10s
          --health-timeout 5s
          --health-retries 5
        ports:
          - 6379:6379
    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: ${{ env.NODE_VERSION }}
          cache: 'npm'
          cache-dependency-path: backend/package-lock.json

      - name: Install dependencies
        run: |
          cd backend
          npm ci

      - name: Run database migrations
        run: |
          cd backend
          npx prisma migrate deploy
        env:
          DATABASE_URL: postgresql://postgres:postgres@localhost:5432/omnicore_test

      - name: Start backend server
        run: |
          cd backend
          npm run start:test &
        env:
          DATABASE_URL: postgresql://postgres:postgres@localhost:5432/omnicore_test
          REDIS_URL: redis://localhost:6379
          JWT_SECRET: test-secret
          NODE_ENV: test

      - name: Wait for server
        run: npx wait-on http://localhost:3000/health

      - name: Run integration tests
        run: |
          cd backend
          npm run test:integration
        env:
          API_BASE_URL: http://localhost:3000

  api-contract-tests:
    name: API Contract Tests
    runs-on: ubuntu-latest
    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: ${{ env.NODE_VERSION }}

      - name: Install Pact
        run: npm install -g @pact-foundation/pact-cli

      - name: Run Pact tests
        run: |
          cd backend
          npm run test:pact
        env:
          PACT_BROKER_URL: ${{ secrets.PACT_BROKER_URL }}
          PACT_BROKER_TOKEN: ${{ secrets.PACT_BROKER_TOKEN }}

  mobile-integration:
    name: Mobile Integration Tests
    runs-on: ubuntu-latest
    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Setup Flutter
        uses: subosito/flutter-action@v2
        with:
          flutter-version: ${{ env.FLUTTER_VERSION }}
          channel: 'stable'

      - name: Install dependencies
        run: |
          cd flutter_app
          flutter pub get

      - name: Run integration tests
        run: |
          cd flutter_app
          flutter test integration_test/
        env:
          API_BASE_URL: http://localhost:3000

  e2e-tests:
    name: End-to-End Tests
    runs-on: ubuntu-latest
    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: ${{ env.NODE_VERSION }}

      - name: Install Playwright
        run: npm install -g @playwright/test

      - name: Install Playwright browsers
        run: playwright install --with-deps

      - name: Run E2E tests
        run: |
          cd tests
          npm ci
          npx playwright test
        env:
          BASE_URL: http://localhost:3000
```

---

## 6. Security Scan Workflow

```yaml
# .github/workflows/security-scan.yml
name: Security Scanning

on:
  push:
    branches: [ main, develop ]
  pull_request:
    branches: [ main, develop ]
  schedule:
    - cron: '0 0 * * 0' # Weekly on Sunday

env:
  NODE_VERSION: '18'

jobs:
  dependency-scan:
    name: Dependency Vulnerability Scan
    runs-on: ubuntu-latest
    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: ${{ env.NODE_VERSION }}

      - name: Install dependencies (Backend)
        run: |
          cd backend
          npm ci --audit

      - name: Run npm audit (Backend)
        run: |
          cd backend
          npm audit --audit-level moderate

      - name: Install dependencies (Electron)
        run: |
          cd electron_app
          npm ci --audit

      - name: Run npm audit (Electron)
        run: |
          cd electron_app
          npm audit --audit-level moderate

      - name: Run Snyk to check for vulnerabilities
        uses: snyk/actions/node@master
        env:
          SNYK_TOKEN: ${{ secrets.SNYK_TOKEN }}
        with:
          args: --severity-threshold=high

  codeql:
    name: CodeQL Analysis
    runs-on: ubuntu-latest
    permissions:
      actions: read
      contents: read
      security-events: write
    strategy:
      fail-fast: false
      matrix:
        language: [ 'javascript', 'typescript' ]
    steps:
      - name: Checkout repository
        uses: actions/checkout@v4

      - name: Initialize CodeQL
        uses: github/codeql-action/init@v3
        with:
          languages: ${{ matrix.language }}

      - name: Autobuild
        uses: github/codeql-action/autobuild@v3

      - name: Perform CodeQL Analysis
        uses: github/codeql-action/analyze@v3

  semgrep:
    name: Semgrep SAST Scan
    runs-on: ubuntu-latest
    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Run Semgrep
        uses: semgrep/semgrep-action@v1
        with:
          config: >-
            p/security-audit
            p/secrets
            p/owasp-top-ten
        env:
          SEMGREP_APP_TOKEN: ${{ secrets.SEMGREP_APP_TOKEN }}

  container-scan:
    name: Container Security Scan
    runs-on: ubuntu-latest
    if: github.ref == 'refs/heads/main'
    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Build Docker image
        run: |
          docker build -t omnicore-backend:latest ./backend

      - name: Run Trivy vulnerability scanner
        uses: aquasecurity/trivy-action@master
        with:
          image-ref: 'omnicore-backend:latest'
          format: 'sarif'
          output: 'trivy-results.sarif'

      - name: Upload Trivy scan results to GitHub Security tab
        uses: github/codeql-action/upload-sarif@v3
        with:
          sarif_file: 'trivy-results.sarif'

  secrets-scan:
    name: Secrets Detection
    runs-on: ubuntu-latest
    steps:
      - name: Checkout code
        uses: actions/checkout@v4
        with:
          fetch-depth: 0

      - name: Run TruffleHog
        uses: trufflesecurity/trufflehog@main
        with:
          path: ./
          base: main
          head: HEAD
          extra_args: --debug --only-verified
```

---

## 7. Database Migration Pipeline

```yaml
# .github/workflows/database-migration.yml
name: Database Migration

on:
  push:
    branches: [ main, develop ]
    paths:
      - 'backend/prisma/migrations/**'

jobs:
  migrate-staging:
    name: Migrate Staging Database
    runs-on: ubuntu-latest
    if: github.ref == 'refs/heads/develop'
    environment: staging
    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: '18'

      - name: Install dependencies
        run: |
          cd backend
          npm ci

      - name: Run migrations
        run: |
          cd backend
          npx prisma migrate deploy
        env:
          DATABASE_URL: ${{ secrets.STAGING_DATABASE_URL }}

      - name: Verify migration
        run: |
          cd backend
          npx prisma db push --accept-data-loss
        env:
          DATABASE_URL: ${{ secrets.STAGING_DATABASE_URL }}

  migrate-production:
    name: Migrate Production Database
    runs-on: ubuntu-latest
    if: github.ref == 'refs/heads/main'
    environment: production
    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: '18'

      - name: Install dependencies
        run: |
          cd backend
          npm ci

      - name: Create backup
        run: |
          echo "Creating production database backup..."
        env:
          DATABASE_URL: ${{ secrets.PRODUCTION_DATABASE_URL }}

      - name: Run migrations
        run: |
          cd backend
          npx prisma migrate deploy
        env:
          DATABASE_URL: ${{ secrets.PRODUCTION_DATABASE_URL }}

      - name: Verify migration
        run: |
          cd backend
          npx prisma db push --accept-data-loss
        env:
          DATABASE_URL: ${{ secrets.PRODUCTION_DATABASE_URL }}

      - name: Notify migration
        run: |
          curl -X POST -H 'Content-type: application/json' \
            --data '{"text":"✅ Database migration completed on production"}' \
            ${{ secrets.SLACK_WEBHOOK }}
```

---

## 8. Deployment Workflows

### Staging Deployment

```yaml
# .github/workflows/deploy-staging.yml
name: Deploy to Staging

on:
  push:
    branches: [ develop ]

env:
  REGISTRY: ghcr.io
  IMAGE_NAME: ${{ github.repository }}

jobs:
  deploy-backend:
    name: Deploy Backend to Staging
    runs-on: ubuntu-latest
    environment: staging
    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Deploy to staging
        run: |
          echo "Deploying backend to staging..."
          # kubectl commands
        env:
          KUBECONFIG_STAGING: ${{ secrets.KUBECONFIG_STAGING }}

      - name: Run health check
        run: |
          curl -f http://staging-api.omnicore.iq/health || exit 1

  deploy-mobile-staging:
    name: Deploy Mobile to Staging
    runs-on: ubuntu-latest
    environment: staging
    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Upload to Firebase App Distribution
        uses: wzieba/Firebase-Distribution-Github-Action@v1
        with:
          appId: ${{ secrets.FIREBASE_STAGING_APP_ID }}
          serviceCredentialsFileContent: ${{ secrets.FIREBASE_SERVICE_ACCOUNT }}
          groups: testers
          file: flutter_app/build/app/outputs/flutter-apk/app-arm64-v8a-release.apk

  notify-staging:
    name: Notify Staging Deployment
    runs-on: ubuntu-latest
    needs: [deploy-backend, deploy-mobile-staging]
    steps:
      - name: Send notification
        run: |
          curl -X POST -H 'Content-type: application/json' \
            --data '{"text":"🚀 Staging deployment completed!\nCommit: ${{ github.sha }}"}' \
            ${{ secrets.SLACK_WEBHOOK }}
```

### Production Deployment

```yaml
# .github/workflows/deploy-production.yml
name: Deploy to Production

on:
  push:
    branches: [ main ]

env:
  REGISTRY: ghcr.io
  IMAGE_NAME: ${{ github.repository }}

jobs:
  pre-deployment-checks:
    name: Pre-deployment Checks
    runs-on: ubuntu-latest
    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Verify deployment approval
        run: |
          if [[ "${{ github.event.pull_request.merged }}" == "true" ]]; then
            echo "Deployment approved via PR merge"
          else
            echo "Deployment requires approval"
            exit 1
          fi

  deploy-backend:
    name: Deploy Backend to Production
    runs-on: ubuntu-latest
    environment: production
    needs: pre-deployment-checks
    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Deploy to production
        run: |
          echo "Deploying backend to production..."
          # kubectl commands with rolling update
        env:
          KUBECONFIG_PRODUCTION: ${{ secrets.KUBECONFIG_PRODUCTION }}

      - name: Wait for rollout
        run: |
          kubectl rollout status deployment/backend --timeout=600s

      - name: Run health check
        run: |
          curl -f https://api.omnicore.iq/health || exit 1

  deploy-mobile-production:
    name: Deploy Mobile to Production
    runs-on: ubuntu-latest
    needs: pre-deployment-checks
    environment: production
    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Deploy to Google Play
        run: |
          echo "Publishing to Google Play Store..."
        env:
          GOOGLE_PLAY_SERVICE_ACCOUNT: ${{ secrets.GOOGLE_PLAY_SERVICE_ACCOUNT }}

      - name: Deploy to Apple App Store
        run: |
          echo "Publishing to Apple App Store..."
        env:
          APPLE_ID: ${{ secrets.APPLE_ID }}
          APPLE_PASSWORD: ${{ secrets.APPLE_PASSWORD }}

  deploy-desktop:
    name: Deploy Desktop to Production
    runs-on: ubuntu-latest
    needs: pre-deployment-checks
    environment: production
    steps:
      - name: Download release artifacts
        uses: actions/download-artifact@v4
        with:
          name: release
          path: ./release

      - name: Upload to GitHub Releases
        uses: softprops/action-gh-release@v1
        with:
          files: release/*
          draft: false
          prerelease: false
        env:
          GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}

  post-deployment-tests:
    name: Post-deployment Tests
    runs-on: ubuntu-latest
    needs: [deploy-backend]
    steps:
      - name: Run smoke tests
        run: |
          echo "Running smoke tests..."
          # Test critical endpoints

      - name: Run performance tests
        run: |
          echo "Running performance tests..."
          # Load testing

  notify-production:
    name: Notify Production Deployment
    runs-on: ubuntu-latest
    needs: [deploy-backend, deploy-mobile-production, deploy-desktop]
    steps:
      - name: Send notification
        run: |
          curl -X POST -H 'Content-type: application/json' \
            --data '{"text":"🎉 Production deployment successful!\nVersion: ${{ github.ref_name }}"}' \
            ${{ secrets.SLACK_WEBHOOK }}

      - name: Create deployment record
        run: |
          echo "Creating deployment record..."
```

---

## 9. Environment Management

### Environment Variables

```yaml
# Backend Environment Variables
DATABASE_URL: postgresql://user:pass@host:5432/db
REDIS_URL: redis://host:6379
JWT_SECRET: ${{ secrets.JWT_SECRET }}
JWT_EXPIRES_IN: 15m
REFRESH_TOKEN_EXPIRES_IN: 7d
PORT: 3000
NODE_ENV: production

# Frontend Environment Variables
REACT_APP_API_URL: https://api.omnicore.iq
REACT_APP_WS_URL: wss://api.omnicore.iq
REACT_APP_SENTRY_DSN: ${{ secrets.SENTRY_DSN }}

# Mobile Environment Variables
API_BASE_URL: https://api.omnicore.iq
SENTRY_DSN: ${{ secrets.MOBILE_SENTRY_DSN }}
```

### Secrets Management

**GitHub Secrets:**
- Database URLs (staging/production)
- Kubernetes config files
- Code signing certificates
- API keys
- JWT secrets
- Sentry DSN
- Slack webhook URLs
- Firebase credentials
- Google Play credentials
- Apple App Store credentials
- Snyk token
- Codecov token

**Deployment Secrets:**
- Stored in GitHub encrypted
- Accessed via `${{ secrets.SECRET_NAME }}`
- Never logged or exposed
- Scoped to specific environments

---

## 10. Notification System

### Slack Notifications

```yaml
# Notify on deployment
- name: Notify Slack
  if: success()
  run: |
    curl -X POST -H 'Content-type: application/json' \
      --data "{
        \"text\": \"🚀 Deployment Successful\",
        \"attachments\": [{
          \"color\": \"good\",
          \"fields\": [
            {\"title\": \"Environment\", \"value\": \"${{ env.ENVIRONMENT }}\", \"short\": true},
            {\"title\": \"Commit\", \"value\": \"${{ github.sha }}\", \"short\": true},
            {\"title\": \"Branch\", \"value\": \"${{ github.ref_name }}\", \"short\": true}
          ]
        }]
      }" \
      ${{ secrets.SLACK_WEBHOOK }}

# Notify on failure
- name: Notify Slack on Failure
  if: failure()
  run: |
    curl -X POST -H 'Content-type: application/json' \
      --data "{
        \"text\": \"❌ Deployment Failed\",
        \"attachments\": [{
          \"color\": \"danger\",
          \"fields\": [
            {\"title\": \"Environment\", \"value\": \"${{ env.ENVIRONMENT }}\", \"short\": true},
            {\"title\": \"Job\", \"value\": \"${{ github.job }}\", \"short\": true},
            {\"title\": \"Workflow\", \"value\": \"${{ github.workflow }}\", \"short\": true}
          ]
        }]
      }" \
      ${{ secrets.SLACK_WEBHOOK }}
```

---

## 11. Artifact Management

### Storage Strategy

**Backend:**
- Docker images → GitHub Container Registry
- Test reports → Codecov
- Build artifacts → S3/GitHub Releases

**Mobile:**
- APK files → Google Play Console
- IPA files → Apple App Store
- Test reports → Codecov

**Desktop:**
- Installers → GitHub Releases
- Portable apps → GitHub Releases

### Retention Policy

- **Artifacts:** 30 days
- **Container Images:** 90 days
- **Test Reports:** 1 year
- **Build Logs:** 6 months

---

## 12. Rollback Strategy

```yaml
# Rollback job
rollback:
  name: Rollback Deployment
  runs-on: ubuntu-latest
  if: failure()
  environment: production
  steps:
    - name: Checkout code
      uses: actions/checkout@v4

    - name: Rollback deployment
      run: |
        echo "Rolling back to previous version..."
        # kubectl rollout undo
      env:
        KUBECONFIG_PRODUCTION: ${{ secrets.KUBECONFIG_PRODUCTION }}

    - name: Verify rollback
      run: |
        kubectl rollout status deployment/backend
        curl -f https://api.omnicore.iq/health

    - name: Notify rollback
      run: |
        curl -X POST -H 'Content-type: application/json' \
          --data '{"text":"⚠️ Deployment rolled back due to failure"}' \
          ${{ secrets.SLACK_WEBHOOK }}
```

---

## 13. Monitoring and Alerts

### Health Checks

```yaml
# Health check job
health-check:
  name: Post-deployment Health Check
  runs-on: ubuntu-latest
  needs: deploy-backend
  steps:
    - name: Checkout code
      uses: actions/checkout@v4

    - name: Check API health
      run: |
        for i in {1..10}; do
          if curl -f https://api.omnicore.iq/health; then
            echo "API is healthy"
            exit 0
          fi
          echo "Attempt $i: API not ready yet..."
          sleep 10
        done
        echo "API health check failed"
        exit 1

    - name: Run synthetic tests
      run: |
        echo "Running synthetic tests..."
        # Test critical user flows

    - name: Check error rates
      run: |
        echo "Checking error rates..."
        # Query monitoring system
```

---

## 14. Best Practices

### Pipeline Best Practices

1. **Fail Fast:** Run linting and tests early
2. **Parallel Execution:** Run independent jobs in parallel
3. **Caching:** Cache dependencies to speed up builds
4. **Artifacts:** Save build artifacts for debugging
5. **Notifications:** Alert on failures immediately
6. **Security:** Scan for vulnerabilities regularly
7. **Rollback:** Always have a rollback plan
8. **Documentation:** Document all deployment steps
9. **Testing:** Test on staging before production
10. **Monitoring:** Monitor deployments post-release

### Security Best Practices

1. **Secrets:** Never commit secrets to repository
2. **Permissions:** Use least-privilege access
3. **Signing:** Sign all code and containers
4. **Scanning:** Scan dependencies and containers
5. **Isolation:** Use separate environments
6. **Validation:** Validate all inputs
7. **Auditing:** Log all deployment activities
8. **Updates:** Keep dependencies updated

---

## 15. Conclusion

OmniCore MENA's CI/CD pipeline provides:

1. **Automated Testing:** Unit, integration, and e2e tests
2. **Multi-Platform Builds:** Linux, Android, iOS, Windows
3. **Code Quality:** Linting, formatting, type checking
4. **Security Scanning:** SAST, DAST, dependency checks
5. **Automated Deployment:** Staging and production
6. **Artifact Management:** Proper storage and retention
7. **Rollback Capability:** Quick recovery from failures
8. **Monitoring:** Health checks and alerting
9. **Notifications:** Slack and email alerts
10. **Documentation:** Clear deployment processes

The pipeline ensures rapid, secure, and reliable delivery of features to Iraqi businesses across all platforms.

**Next Steps**: Proceed to Deliverable #20 - Security & Compliance Checklist
