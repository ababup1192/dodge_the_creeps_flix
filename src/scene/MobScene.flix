// MobScene — Dodge the Creeps enemy mob (RigidBody2D-based)

mod MobScene {

    // ========================================================================
    // Animation Definitions
    // ========================================================================

    pub def mobAnimations(): Map[String, SceneTree.AnimationEntry] =
        Map.insert("fly", {frames = "enemyFlyingAlt_1" :: "enemyFlyingAlt_2" :: Nil},
        Map.insert("swim", {frames = "enemySwimming_1" :: "enemySwimming_2" :: Nil},
        Map.insert("walk", {frames = "enemyWalking_1" :: "enemyWalking_2" :: Nil},
        Map.empty())))

    // ========================================================================
    // Random Animation Selection
    // ========================================================================

    def pickAnimation(): String \ Math.Random =
        let n = Int64.truncateToInt32(Int64.modulo(Math.Random.randomInt64(), 3i64));
        match n {
            case 0 => "fly"
            case 1 => "swim"
            case _ => "walk"
        }

    // ========================================================================
    // Mob Node Building (Godot _ready() equivalent)
    // ========================================================================

    pub def buildMob(name: String, spawnPos: Vec2D.Vec2,
                     velocity: Vec2D.Vec2, direction: Float32): SceneTree.Node \ Math.Random =
        let animation = pickAnimation();
        let mobSprite = AnimatedSprite2D.init({
                name = "MobSprite", pos = Vec2D.zero(),
                size = {x = 54.0f32, y = 67.5f32},
                animations = mobAnimations(),
                initialAnimation = animation
            })
            |> AnimatedSprite2D.fps(3.0f32)
            |> AnimatedSprite2D.play;
        let mobShape = SceneTree.collisionShape2D("MobShape",
            SceneTree.CollisionShapeData.CapsuleShape(27.0f32, 67.5f32));
        let mobNotifier = VisibleOnScreenNotifier2D.init({
            name = "MobNotifier",
            rect = {x = 54.0f32, y = 67.5f32}
        });
        RigidBody2D.init({
            name = name, pos = spawnPos,
            children = mobSprite :: mobShape :: mobNotifier :: Nil
        })
            |> RigidBody2D.velocity(velocity)
            |> RigidBody2D.gravityScale(0.0f32)
            |> RigidBody2D.rotation(direction)
}
