// Game module — types, effects, and game logic for Dodge the Creeps

mod Game {

    pub type alias Vec3 = {r = Float32, g = Float32, b = Float32}

    pub type alias GameState = {
        scene = SceneTree.Node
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
        Nil

    // ========================================================================
    // Game Initialization
    // ========================================================================

    pub def initGame(_playerRow: Int32, _playerCol: Int32): GameState =
        {scene = MainScene.buildInitialScene()}

    // ========================================================================
    // Game Loop
    // ========================================================================

    pub def startGame(): GameState \ Game =
        let state = Game.getInitialState();
        runLoop(state)

    @Tailrec
    def runLoop(state: GameState): GameState \ Game =
        if (Game.shouldClose()) state
        else {
            let newState = updateGame(state);
            Game.render(newState#scene);
            runLoop(newState)
        }

    // ========================================================================
    // Game Logic — per-frame update
    // ========================================================================

    pub def updateGame(state: GameState): GameState \ Game =
        let dt = Game.getDeltaTime();
        {scene = state#scene
            |> processInput
            |> MainScene.stepPhysics(dt)}

    // ========================================================================
    // Input Processing
    // ========================================================================

    def processInput(scene: SceneTree.Node): SceneTree.Node \ Game =
        let dirVel = List.foldLeft((acc, entry) -> {
            let (pressed, direction) = entry;
            if (pressed) Vec2D.add(acc, SceneTree.directionToVec(direction)) else acc
        }, Vec2D.zero(),
            (Game.isKeyPressed(keyW()) or Game.isKeyPressed(keyUp()),    SceneTree.Direction.Up)    ::
            (Game.isKeyPressed(keyS()) or Game.isKeyPressed(keyDown()),  SceneTree.Direction.Down)  ::
            (Game.isKeyPressed(keyA()) or Game.isKeyPressed(keyLeft()),  SceneTree.Direction.Left)  ::
            (Game.isKeyPressed(keyD()) or Game.isKeyPressed(keyRight()), SceneTree.Direction.Right)  :: Nil);

        PlayerScene.movePlayer(dirVel, scene)

}