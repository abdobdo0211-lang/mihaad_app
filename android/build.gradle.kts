import com.android.build.gradle.LibraryExtension

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    if (project.name == "isar_flutter_libs") {
        val sanitizeIsarManifest by tasks.registering {
            doLast {
                val manifestFile = project.file("src/main/AndroidManifest.xml")
                if (manifestFile.exists()) {
                    val sanitized = manifestFile
                        .readText()
                        .replace(Regex("""\s+package="[^"]*""""), "")
                    manifestFile.writeText(sanitized)
                }
            }
        }

        tasks.matching { it.name.startsWith("process") && it.name.endsWith("Manifest") }
            .configureEach {
                dependsOn(sanitizeIsarManifest)
            }
    }

    plugins.withId("com.android.library") {
        extensions.configure<LibraryExtension>("android") {
            if (namespace == null) {
                namespace = if (project.name == "isar_flutter_libs") {
                    "dev.isar.isar_flutter_libs"
                } else {
                    "com.mihaad.${project.name.replace('-', '_')}"
                }
            }
        }
    }
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
