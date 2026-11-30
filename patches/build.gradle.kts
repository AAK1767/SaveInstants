group = "app.morphe"

patches {
    about {
        name = "Save Instants"
        description = "Keeps the Instants you receive on your phone while you view them, and adds a Save Instants page to Instagram's Settings and activity screen to browse, download and manage them. A standalone patch for Morphe."
        source = "https://github.com/AAK1767/SaveInstants"
        author = "AAK1767"
        contact = "https://github.com/AAK1767/SaveInstants/issues"
        website = "https://github.com/AAK1767/SaveInstants"
        license = "GNU General Public License v3.0, with additional GPL section 7 requirements"
    }
}

dependencies {
    compileOnly(libs.morphe.patcher)

    // The patch-list generator writes JSON with it. Compile-time only: the generator runs at build time, and a
    // JSON library inside the bundle would be dead weight loaded into Morphe Manager.
    compileOnly(libs.gson)

    // Required due to smali, or build fails. Can be removed once smali is bumped.
    implementation(libs.guava)

    // Android API stubs defined here.
    compileOnly(project(":patches:stub"))
}

/**
 * Writes ../patches-list.json, which Morphe Manager reads from the repository root to learn a patch
 * source's name and its patches. A source without it shows up as "unnamed" with no patches.
 *
 * It reads the finished bundle, so it runs after buildAndroid. The patcher is on the classpath
 * explicitly: it is a compileOnly dependency of the patches themselves, so it is not inherited.
 */
tasks.register<JavaExec>("generatePatchesList") {
    description = "Writes patches-list.json for Morphe Manager from the built bundle."
    group = "build"
    dependsOn("buildAndroid")
    classpath = sourceSets["main"].runtimeClasspath + configurations["compileClasspath"]
    mainClass.set("app.morphe.util.PatchListGeneratorKt")
    args(project.version.toString())
}