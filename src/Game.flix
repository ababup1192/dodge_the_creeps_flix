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

    // Mouse input — separate effect to avoid handler definition limit
    pub eff Mouse {
        def isMousePressed(): Bool
        def getMouseX(): Float32
        def getMouseY(): Float32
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
    // Game Initialization
    // ========================================================================

    pub def initGame(_playerRow: Int32, _playerCol: Int32): GameState =
        let scene = MainScene.buildInitialScene();
        let scene1 = scene
            |> PlayerScene.hidePlayer
            |> HUDScene.showStartButton;
        {scene = scene1, score = 0, mobCounter = 0, gameOver = true}

    // ========================================================================
    // Game Loop
    // ========================================================================

    pub def startGame(): GameState \ {Game, Mouse, Math.Random} =
        let state = Game.getInitialState();
        runLoop(state)

    @Tailrec
    def runLoop(state: GameState): GameState \ {Game, Mouse, Math.Random} =
        if (Game.shouldClose()) state
        else {
            let newState = updateGame(state);
            Game.render(newState#scene);
            runLoop(newState)
        }

    // ========================================================================
    // Game Logic — per-frame update
    // ========================================================================

    pub def updateGame(state: GameState): GameState \ {Game, Mouse, Math.Random} =
        let dt = Game.getDeltaTime();
        if (state#gameOver) {
            updateGameOver(dt, state)
        } else {
            let sceneWithInput = state#scene |> processInput;
            MainScene.stepFrame(dt, {scene = sceneWithInput | state})
        }

    def updateGameOver(dt: Float32, state: GameState): GameState \ {Game, Mouse, Math.Random} =
        let screenSize: Vec2D.Vec2 = {x = Int32.toFloat32(screenWidth()), y = Int32.toFloat32(screenHeight())};
        let config: SceneTree.PhysicsConfig = { screenSize = screenSize };
        let stepped = run {
            let s = SceneTree.stepAndCollide(state#scene, dt, config)
                |> SceneTree.stepTimers(dt)
                |> SceneTree.processScreenNotifiers(screenSize)
                |> SceneTree.stepAnimations(dt);
            {scene = s | state}
        }
        with handler SceneTree.OnCollision {
            def bodyEntered(_nodeName, _selfPos, _body, k) = k(())
            def areaEntered(_nodeName, _selfPos, _body, k) = k(())
        }
        with handler SceneTree.OnTimeout {
            def timeout(timerName, k) =
                let st = k(());
                if (timerName == HUDScene.messageTimerName()) {
                    let s = HUDScene.showStartButton(st#scene);
                    {scene = s | st}
                } else st
        }
        with handler SceneTree.OnScreenExited {
            def screenExited(bodyName, k) =
                let st = k(());
                {scene = SceneTree.filterChildren(MainScene.mobsName(),
                    child -> not (SceneTree.nodeName(child) == bodyName), st#scene) | st}
        };
        let clicked = Mouse.isMousePressed();
        if (clicked) {
            let mousePos: Vec2D.Vec2 = {x = Mouse.getMouseX(), y = Mouse.getMouseY()};
            if (isButtonClicked(HUDScene.startButtonName(), mousePos, stepped#scene))
                MainScene.newGame(stepped)
            else stepped
        } else stepped

    def isButtonClicked(buttonName: String, mousePos: Vec2D.Vec2, scene: SceneTree.Node): Bool =
        let textDrawables = SceneTree.collectTextDrawables(scene, Vec2D.zero());
        let buttons = List.filter(td -> td#isButton and td#nodeName == buttonName, textDrawables);
        List.exists(td -> {
            let halfW = td#fontSize * 3.0f32;
            let halfH = td#fontSize * 0.6f32;
            let bx = td#position#x;
            let by = td#position#y;
            mousePos#x >= bx - halfW and mousePos#x <= bx + halfW and
            mousePos#y >= by - halfH and mousePos#y <= by + halfH
        }, buttons)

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