const fs = require('fs');
const { execSync } = require('child_process');
const path = require('path');

// Configuration
const KEYSTORE_PATH = 'D:\\AndroidPlayStore\\Dummy\\dummy-keystore.jks';
const KEYSTORE_PASSWORD = '123 456 789';
const KEY_ALIAS = 'dummy'; 
const KEY_PASSWORD = '123 456 789';

function getVersion() {
    try {
        const pubspec = fs.readFileSync('pubspec.yaml', 'utf8');
        const versionMatch = pubspec.match(/^version:\s+([^\s+]+)/m);
        return versionMatch ? versionMatch[1] : '1.0.0';
    } catch (e) {
        return '1.0.0';
    }
}

function build() {
    const version = getVersion();
    console.log(`Building Tareyton v${version}...`);

    // 1. Create temporary key.properties for the build
    const keyPropsPath = path.join('android', 'key.properties');
    const keyPropsContent = [
        `storePassword=${KEYSTORE_PASSWORD}`,
        `keyPassword=${KEY_PASSWORD}`,
        `keyAlias=${KEY_ALIAS}`,
        `storeFile=${KEYSTORE_PATH.replace(/\\/g, '/')}`
    ].join('\n');

    console.log('Setting up temporary signing configuration...');
    fs.writeFileSync(keyPropsPath, keyPropsContent);

    try {
        // 2. Run flutter build
        console.log('Running flutter build apk --release...');
        // Using shell: true to handle command resolution better on Windows
        execSync('flutter build apk --release', { stdio: 'inherit', shell: true });

        // 3. Prepare deploy directory
        const deployDir = path.join(__dirname, '..', 'deploy');
        if (!fs.existsSync(deployDir)) {
            fs.mkdirSync(deployDir, { recursive: true });
        }

        // 4. Move and rename APK
        const sourceApk = path.join('build', 'app', 'outputs', 'flutter-apk', 'app-release.apk');
        const destApkName = `teryton_v${version}.apk`;
        const destApkPath = path.join(deployDir, destApkName);

        if (fs.existsSync(sourceApk)) {
            console.log(`Moving and renaming APK to ${destApkPath}...`);
            fs.copyFileSync(sourceApk, destApkPath);
            console.log('Build successful!');
        } else {
            console.error('Build output APK not found at: ' + sourceApk);
        }
    } catch (error) {
        console.error('Build failed:', error.message);
    } finally {
        // 5. Cleanup key.properties
        if (fs.existsSync(keyPropsPath)) {
            console.log('Cleaning up temporary signing configuration...');
            fs.unlinkSync(keyPropsPath);
        }
    }
}

build();
