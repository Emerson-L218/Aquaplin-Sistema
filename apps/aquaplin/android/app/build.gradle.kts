import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Chave de assinatura fixa do app do técnico (para o Android aceitar
// atualizar por cima). Vem de android/key.properties (nunca vai para o
// repositório) ou das variáveis de ambiente do GitHub Actions. Sem ela, o
// APK sai assinado com a chave de testes.
val propsAssinatura = Properties().apply {
    val arquivo = rootProject.file("key.properties")
    if (arquivo.exists()) arquivo.inputStream().use { load(it) }
}
fun assinatura(chave: String, ambiente: String): String? =
    propsAssinatura.getProperty(chave) ?: System.getenv(ambiente)?.takeIf { it.isNotBlank() }
val arquivoChave = assinatura("storeFile", "AQUAPLIN_KEYSTORE_PATH")

android {
    namespace = "br.com.aquaplin.aquaplin"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "br.com.aquaplin.aquaplin"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (arquivoChave != null) {
            create("aquaplin") {
                storeFile = file(arquivoChave)
                storePassword = assinatura("storePassword", "AQUAPLIN_KEYSTORE_PASSWORD")
                keyAlias = assinatura("keyAlias", "AQUAPLIN_KEY_ALIAS")
                keyPassword = assinatura("keyPassword", "AQUAPLIN_KEY_PASSWORD")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (arquivoChave != null) {
                signingConfigs.getByName("aquaplin")
            } else {
                signingConfigs.getByName("debug")
            }
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

dependencies {
    // FileProvider: entrega o APK baixado ao instalador do Android.
    implementation("androidx.core:core:1.13.1")
}
