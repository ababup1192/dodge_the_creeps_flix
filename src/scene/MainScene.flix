// MainScene — top-level scene for Dodge the Creeps

mod MainScene {
    use SceneTree.childName

    def screenW(): Float32 = Int32.toFloat32(Game.screenWidth())
    def screenH(): Float32 = Int32.toFloat32(Game.screenHeight())

    def startPos(): Vec2D.Vec2 = {x = 240.0f32, y = 450.0f32}

    // Node names
    pub def rootName(): String = "Root"
    pub def mobsName(): String = "Mobs"
    pub def mobTimerName(): String = "MobTimer"
    pub def scoreTimerName(): String = "ScoreTimer"
    pub def startTimerName(): String = "StartTimer"
    pub def startPositionName(): String = "StartPosition"

    def mobPathData(): SceneTree.PathData = {
        points =
            {x = 0.0f32, y = 0.0f32} ::
            {x = screenW(), y = 0.0f32} ::
            {x = screenW(), y = screenH()} ::
            {x = 0.0f32, y = screenH()} ::
            Nil
    }

    // ========================================================================
    // Build Initial Scene
    // ========================================================================

    pub def buildInitialScene(): SceneTree.Node =
        let player = PlayerScene.buildPlayer(startPos());
        let mobTimer = Timer2D.init({name = mobTimerName(), waitTime = 0.5f32, oneShot = false});
        let scoreTimer = Timer2D.init({name = scoreTimerName(), waitTime = 1.0f32, oneShot = false});
        let startTimer = Timer2D.init({name = startTimerName(), waitTime = 2.0f32, oneShot = true});
        let startPosition = Marker2D.init({name = startPositionName(), pos = startPos()});
        let mobs = SceneTree.node2D(mobsName(), Vec2D.zero(), Nil);
        let hud = HUDScene.buildHUD();
        SceneTree.node2D(rootName(), Vec2D.zero(),
            player :: mobs :: mobTimer :: scoreTimer :: startTimer :: startPosition :: hud :: Nil)

    // ========================================================================
    // New Game
    // ========================================================================

    pub def newGame(state: Game.GameState): Game.GameState \ Game.Audio =
        Game.Audio.playAudio("music");
        {scene = state#scene
            |> removeAllMobs
            |> PlayerScene.startPlayer(startPos())
            |> SceneTree.startTimer(startTimerName())
            |> HUDScene.hideStartButton
            |> HUDScene.showMessage("Get Ready!")
            |> HUDScene.updateScore(0),
         score = 0, mobCounter = 0, gameOver = false}

    // ========================================================================
    // Game Over
    // ========================================================================

    pub def gameOverState(state: Game.GameState): Game.GameState \ Game.Audio =
        Game.Audio.stopAudio("music");
        Game.Audio.playAudio("death");
        {scene = state#scene
            |> SceneTree.stopTimer(scoreTimerName())
            |> SceneTree.stopTimer(mobTimerName())
            |> PlayerScene.hidePlayer
            |> HUDScene.showGameOver,
         gameOver = true | state}

    // ========================================================================
    // Per-frame Step
    // ========================================================================

    pub def stepFrame(dt: Float32, state: Game.GameState): Game.GameState \ {Math.Random, Game.Audio, Game.Mouse} =
        let screenSize = {x = screenW(), y = screenH()};
        let config: SceneTree.PhysicsConfig = {
            screenSize = screenSize
        };
        let go = state#gameOver;
        run {
            {scene = SceneTree.stepAndCollide(state#scene, dt, config)
                |> SceneTree.stepTimers(dt)
                |> SceneTree.processScreenNotifiers(screenSize)
                |> SceneTree.stepAnimations(dt)
                |> (s -> if (go) SceneTree.processButtonClicks(s)
                         else clampPlayerToScreen(screenSize, s))
             | state}
        }
        with handler SceneTree.OnCollision {
            def bodyEntered(_nodeName, _selfPos, _body, k) = k(())
            def areaEntered(nodeName, _selfPos, _body, k) =
                if (not go and nodeName == PlayerScene.playerName())
                    gameOverState(k(()))
                else
                    k(())
        }
        with handler SceneTree.OnTimeout {
            def timeout(timerName, k) =
                let st = k(());
                if (timerName == startTimerName()) {
                    {scene = st#scene
                        |> SceneTree.startTimer(mobTimerName())
                        |> SceneTree.startTimer(scoreTimerName())
                        |> HUDScene.hideMessage
                     | st}
                }
                else if (timerName == scoreTimerName()) {
                    let newScore = st#score + 1;
                    {scene = HUDScene.updateScore(newScore, st#scene), score = newScore | st}
                }
                else if (timerName == mobTimerName()) { spawnMob(st) }
                else if (timerName == childName(HUDScene.Child.MessageTimer)) {
                    if (st#gameOver) {scene = HUDScene.showStartButton(st#scene) | st}
                    else st
                }
                else st
        }
        with handler SceneTree.OnScreenExited {
            def screenExited(bodyName, k) =
                let st = k(());
                {scene = SceneTree.filterChildren(mobsName(),
                    child -> not (SceneTree.nodeName(child) == bodyName), st#scene) | st}
        }
        with handler SceneTree.OnButtonPressed {
            def buttonPressed(buttonName, k) =
                let st = k(());
                if (buttonName == childName(HUDScene.Child.StartButton))
                    newGame(st)
                else st
        }

    // ========================================================================
    // Spawn Mob
    // ========================================================================

    def randomFloat32(): Float32 \ Math.Random =
        Float64.truncateToFloat32(Math.Random.randomFloat64())

    def spawnMob(state: Game.GameState): Game.GameState \ Math.Random =
        let mobId = state#mobCounter;
        let mobName = "Mob_${mobId}";

        // Random position on the path (0.0 to 1.0)
        let t = randomFloat32();

        // Get path data
        let (spawnPos, normal) = SceneTree.pathSample(t, mobPathData());

        // Direction: inward normal + random jitter ±45°
        let jitterRad = (randomFloat32() - 0.5f32) * (3.14159265f32 / 2.0f32);
        let direction = Vec2D.rotated(normal, jitterRad);

        let velocity = Vec2D.mul(direction, 150.0f32 + randomFloat32() * 100.0f32);
        let directionAngle = Vec2D.angle(direction);

        {scene = SceneTree.addChild(mobsName(),
            MobScene.buildMob(mobName, spawnPos, velocity, directionAngle), state#scene),
         mobCounter = mobId + 1 | state}

    // ========================================================================
    // Remove all mobs
    // ========================================================================

    def removeAllMobs(scene: SceneTree.Node): SceneTree.Node =
        SceneTree.filterChildren(mobsName(), _ -> false, scene)

    // ========================================================================
    // Helpers
    // ========================================================================

    def clampPlayerToScreen(screenSize: Vec2D.Vec2, scene: SceneTree.Node): SceneTree.Node =
        match SceneTree.globalPosition(PlayerScene.playerName(), scene) {
            case None => scene
            case Some(pos) =>
                let cx = Float32.max(0.0f32, Float32.min(screenSize#x, pos#x));
                let cy = Float32.max(0.0f32, Float32.min(screenSize#y, pos#y));
                SceneTree.setNodePosition(PlayerScene.playerName(), {x = cx, y = cy}, scene)
        }

}
