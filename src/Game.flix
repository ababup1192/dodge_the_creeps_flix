// Game module — types, effects, and game logic for Dodge the Creeps

mod Game {

    pub type alias Vec3 = {r = Float32, g = Float32, b = Float32}

    pub type alias GameState = {
        scene      = SceneTree.Node,
        score      = Int32,
        mobCounter = Int32,
        gameOver   = Bool
    }

    pub type alias TextureRegistry = Map[String, Int32]

    pub eff Game {
        def getInitialState(): GameState
        def render(scene: SceneTree.Node): Unit
        def shouldClose(): Bool
        def getDeltaTime(): Float32
        def isKeyPressed(keyCode: Int32): Bool
    }

    // ========================================================================
    // Constants
    // ========================================================================

    pub def screenWidth(): Int32 = 480
    pub def screenHeight(): Int32 = 720

    // WASD keys
    pub def keyW(): Int32 = 87
    pub def keyA(): Int32 = 65
    pub def keyS(): Int32 = 83
    pub def keyD(): Int32 = 68
    // Arrow keys
    pub def keyUp(): Int32 = 265
    pub def keyDown(): Int32 = 264
    pub def keyLeft(): Int32 = 263
    pub def keyRight(): Int32 = 262

    // ========================================================================
    // Texture Manifest
    // ========================================================================

    pub def textureManifest(): List[(String, String, Bool)] =
        ("playerGrey_walk1", "textures/playerGrey_walk1.png", true) ::
        ("playerGrey_walk2", "textures/playerGrey_walk2.png", true) ::
        ("playerGrey_up1", "textures/playerGrey_up1.png", true) ::
        ("playerGrey_up2", "textures/playerGrey_up2.png", true) ::
        ("enemyFlyingAlt_1", "textures/enemyFlyingAlt_1.png", true) ::
        ("enemyFlyingAlt_2", "textures/enemyFlyingAlt_2.png", true) ::
        ("enemySwimming_1", "textures/enemySwimming_1.png", true) ::
        ("enemySwimming_2", "textures/enemySwimming_2.png", true) ::
        ("enemyWalking_1", "textures/enemyWalking_1.png", true) ::
        ("enemyWalking_2", "textures/enemyWalking_2.png", true) ::
        Nil

    // ========================================================================
    // Game Initialization
    // ========================================================================

    pub def initGame(_playerRow: Int32, _playerCol: Int32): GameState =
        let scene = MainScene.buildInitialScene();
        let state: GameState = {scene = scene, score = 0, mobCounter = 0, gameOver = false};
        MainScene.newGame(state)

    // ========================================================================
    // Game Loop
    // ========================================================================

    pub def startGame(): GameState \ {Game, Math.Random} =
        let state = Game.getInitialState();
        runLoop(state)

    @Tailrec
    def runLoop(state: GameState): GameState \ {Game, Math.Random} =
        if (Game.shouldClose()) state
        else {
            let newState = updateGame(state);
            Game.render(newState#scene);
            runLoop(newState)
        }

    // ========================================================================
    // Game Logic — per-frame update
    // ========================================================================

    pub def updateGame(state: GameState): GameState \ {Game, Math.Random} =
        let dt = Game.getDeltaTime();
        if (state#gameOver) {
            state
        } else {
            let sceneWithInput = state#scene |> processInput;
            MainScene.stepFrame(dt, {scene = sceneWithInput | state})
        }

    // ========================================================================
    // Input Processing
    // ========================================================================

    def readInputDirection(): Vec2D.Vec2 \ Game =
        let w = Game.isKeyPressed(keyW()) or Game.isKeyPressed(keyUp());
        let s = Game.isKeyPressed(keyS()) or Game.isKeyPressed(keyDown());
        let a = Game.isKeyPressed(keyA()) or Game.isKeyPressed(keyLeft());
        let d = Game.isKeyPressed(keyD()) or Game.isKeyPressed(keyRight());
        List.foldLeft((acc, entry) -> {
            let (pressed, direction) = entry;
            if (pressed) Vec2D.add(acc, SceneTree.directionToVec(direction)) else acc
        }, Vec2D.zero(),
            (w, SceneTree.Direction.Up)    ::
            (s, SceneTree.Direction.Down)  ::
            (a, SceneTree.Direction.Left)  ::
            (d, SceneTree.Direction.Right) :: Nil)

    def processInput(scene: SceneTree.Node): SceneTree.Node \ Game =
        let dirVel = readInputDirection();
        PlayerScene.movePlayer(dirVel, scene)

}