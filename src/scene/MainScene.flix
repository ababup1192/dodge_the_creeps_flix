// MainScene — top-level scene for Dodge the Creeps

mod MainScene {
    pub def buildInitialScene(): SceneTree.Node =
        let player = PlayerScene.buildPlayer({x = 240.0f32, y = 360.0f32});
        SceneTree.node2D("Root", Vec2D.zero(), player :: Nil)

    pub def stepPhysics(dt: Float32, scene: SceneTree.Node): SceneTree.Node =
        let screenSize = {x = Int32.toFloat32(Game.screenWidth()), y = Int32.toFloat32(Game.screenHeight())};
        let config: SceneTree.PhysicsConfig = {
            screenSize = screenSize,
            anchorPos = Vec2D.zero(),
            anchorWidth = 0.0f32
        };
        let stepped = run {
            SceneTree.stepAndCollide(scene, dt, config)
        } with handler SceneTree.OnCollision {
            def bodyEntered(_nodeName, _selfPos, _body, k) = k(())
            def areaEntered(_nodeName, _selfPos, _body, k) = k(())
        };
        stepped
            |> clampPlayerToScreen(screenSize)
            |> SceneTree.stepAnimations(dt)

    def clampPlayerToScreen(screenSize: Vec2D.Vec2, scene: SceneTree.Node): SceneTree.Node =
        match SceneTree.globalPosition(PlayerScene.playerName(), scene) {
            case None => scene
            case Some(pos) =>
                let cx = Float32.max(0.0f32, Float32.min(screenSize#x, pos#x));
                let cy = Float32.max(0.0f32, Float32.min(screenSize#y, pos#y));
                SceneTree.setNodePosition(PlayerScene.playerName(), {x = cx, y = cy}, scene)
        }
}
