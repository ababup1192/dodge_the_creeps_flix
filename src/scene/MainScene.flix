// MainScene — top-level scene for Dodge the Creeps

mod MainScene {
    pub def buildInitialScene(): SceneTree.Node =
        let player = PlayerScene.buildPlayer({x = 240.0f32, y = 360.0f32});
        SceneTree.node2D("Root", Vec2D.zero(), player :: Nil)

    pub def stepPhysics(dt: Float32, scene: SceneTree.Node): SceneTree.Node =
        scene
            |> SceneTree.stepAnimations(dt)
}
