// Game module — types, effects, and game logic for Dodge the Creeps

mod Game {
    use SceneTree.childName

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

    // Mouse input — separate effect to avoid handler definition limit
    pub eff Mouse {
        def isMousePressed(): Bool
        def getMouseX(): Float32
        def getMouseY(): Float32
    }

    // Audio — BGM and sound effects
    pub eff Audio {
        def playAudio(name: String): Unit
        def stopAudio(name: String): Unit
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
    // Enter key
    pub def keyEnter(): Int32 = 257

    // ========================================================================
    // Font
    // ========================================================================

    pub def defaultFont(): String = "textures/UDEVGothic-Regular.ttf"

    pub def fontManifest(): List[String] =
        defaultFont() :: Nil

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
    // Audio Manifest
    // ========================================================================

    /// (名前, ファイルパス, ループ再生するか)
    pub def audioManifest(): List[(String, String, Bool)] =
        ("music", "sounds/House In a Forest Loop.ogg", true) ::
        ("death", "sounds/gameover.wav", false) ::
        Nil

    // ========================================================================
    // Game Initialization
    // ========================================================================

    pub def initGame(_playerRow: Int32, _playerCol: Int32): GameState =
        let scene = MainScene.buildInitialScene()
            |> PlayerScene.hidePlayer
            |> HUDScene.showStartButton;
        {scene = scene, score = 0, mobCounter = 0, gameOver = true}

    // ========================================================================
    // Game Loop
    // ========================================================================

    pub def startGame(): GameState \ {Game, Mouse, Audio, Math.Random} =
        let state = Game.getInitialState();
        runLoop(state)

    @Tailrec
    def runLoop(state: GameState): GameState \ {Game, Mouse, Audio, Math.Random} =
        if (Game.shouldClose()) state
        else {
            let newState = updateGame(state);
            Game.render(newState#scene);
            runLoop(newState)
        }

    // ========================================================================
    // Game Logic — per-frame update
    // ========================================================================

    pub def updateGame(state: GameState): GameState \ {Game, Mouse, Audio, Math.Random} =
        let dt = Game.getDeltaTime();
        let st = MainScene.stepFrame(dt,
            if (not state#gameOver) {scene = processInput(state#scene) | state}
            else state);
        // Enter key also starts the game when the start button is visible
        if (st#gameOver and Game.isKeyPressed(keyEnter()) and SceneTree.isButtonVisible(childName(HUDScene.Child.StartButton), st#scene))
            MainScene.newGame(st)
        else st

    // ========================================================================
    // Input Processing
    // ========================================================================

    def readInputDirection(): Vec2D.Vec2 \ Game =
        let x = (if (Game.isKeyPressed(keyD()) or Game.isKeyPressed(keyRight())) 1.0f32 else 0.0f32)
               - (if (Game.isKeyPressed(keyA()) or Game.isKeyPressed(keyLeft()))  1.0f32 else 0.0f32);
        let y = (if (Game.isKeyPressed(keyS()) or Game.isKeyPressed(keyDown()))  1.0f32 else 0.0f32)
               - (if (Game.isKeyPressed(keyW()) or Game.isKeyPressed(keyUp()))   1.0f32 else 0.0f32);
        {x = x, y = y}

    def processInput(scene: SceneTree.Node): SceneTree.Node \ Game =
        PlayerScene.movePlayer(readInputDirection(), scene)

}