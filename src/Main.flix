// Dodge the Creeps — tile-based game in Flix

mod MacOSLauncher {
    import java.lang.ProcessBuilder
    import java.lang.System
    import java.util.ArrayList

    /// On macOS, relaunches with -XstartOnFirstThread if not already set.
    /// Returns true if relaunched (caller should exit).
    pub def ensureMainThread(): Bool \ IO =
        let osName = System.getProperty("os.name");
        if (Object.isNull(osName) or not String.contains({substr = "Mac"}, osName))
            false
        else if (not Object.isNull(System.getProperty("game.relaunched")))
            false
        else {
            println("Relaunching with -XstartOnFirstThread...");
            let javaHome = System.getProperty("java.home");
            let javaBin = "${javaHome}/bin/java";
            let args = new ArrayList();
            discard args.add(javaBin);
            discard args.add("-XstartOnFirstThread");
            discard args.add("-Dgame.relaunched=true");
            discard args.add("-jar");
            discard args.add("bin/flix.jar");
            discard args.add("run");
            let pb = new ProcessBuilder(args);
            discard pb.inheritIO();
            let proc = pb.start();
            let code = proc.waitFor();
            System.exit(code);
            true
        }
}

def main(): Unit \ IO =
    if (MacOSLauncher.ensureMainThread()) ()
    else {
        println("Dodge the Creeps");
        discard run {
            Game.startGame()
        } with LwjglLayer.withLwjgl
          with Math.Random.runWithIO;
        println("Game ended.")
    }
