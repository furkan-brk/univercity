allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// Keep build outputs in a fixed path without spaces to avoid Windows path-escaping issues.
val sharedBuildDir = rootProject.layout.dir(rootProject.providers.provider { file("C:/Android/univercity-build") })
rootProject.layout.buildDirectory.set(sharedBuildDir)

subprojects {
    layout.buildDirectory.set(sharedBuildDir.map { it.dir(name) })
    evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(sharedBuildDir)
}