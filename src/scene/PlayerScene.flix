// PlayerScene — Dodge the Creeps player (Area2D-based)

mod PlayerScene {
    pub def playerName(): String = "Player"

    // ========================================================================
    // Animation Definitions
    // ========================================================================

    pub def playerAnimations(): Map[String, SceneTree.AnimationEntry] =
        Map.insert("walk", {frames = "playerGrey_walk1" :: "playerGrey_walk2" :: Nil},
        Map.insert("up", {frames = "playerGrey_up1" :: "playerGrey_up2" :: Nil},
        Map.empty()))

    // ========================================================================
    // Player Node Building
    // ========================================================================

    pub def buildPlayer(startPos: Vec2D.Vec2): SceneTree.Node =
        let playerSprite = AnimatedSprite2D.init({
                name = "PlayerSprite", pos = Vec2D.zero(),
                size = {x = 54.0f32, y = 67.5f32},
                animations = playerAnimations(),
                initialAnimation = "walk"
            })
            |> AnimatedSprite2D.fps(6.0f32);
        let playerShape = SceneTree.collisionShape2D("PlayerShape",
            SceneTree.CollisionShapeData.CapsuleShape(27.0f32, 67.5f32));
        Area2D.init({
            name = playerName(), pos = startPos,
            children = playerSprite :: playerShape :: Nil
        })

}
