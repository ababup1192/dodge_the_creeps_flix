// HUDScene — Score display, message, and start button

mod HUDScene {

    // Node names
    pub def hudName(): String = "HUD"
    pub def scoreLabelName(): String = "ScoreLabel"
    pub def messageName(): String = "Message"
    pub def titleLine2Name(): String = "TitleLine2"
    pub def startButtonName(): String = "StartButton"
    pub def messageTimerName(): String = "MessageTimer"

    // ========================================================================
    // Build HUD
    // ========================================================================

    pub def buildHUD(): SceneTree.Node =
        let scoreLabel = Label2D.init({
                name = scoreLabelName(), pos = {x = 240.0f32, y = 44.0f32},
                text = "0", fontSize = 48.0f32
            })
            |> Label2D.centered(true);
        let message = Label2D.init({
                name = messageName(), pos = {x = 240.0f32, y = 340.0f32},
                text = "", fontSize = 64.0f32
            })
            |> Label2D.centered(true)
            |> Label2D.visible(false);
        let titleLine2 = Label2D.init({
                name = titleLine2Name(), pos = {x = 240.0f32, y = 378.0f32},
                text = "", fontSize = 64.0f32
            })
            |> Label2D.centered(true)
            |> Label2D.visible(false);
        let startButton = Button2D.init({
                name = startButtonName(), pos = {x = 240.0f32, y = 540.0f32},
                text = "Start", fontSize = 48.0f32
            });
        let messageTimer = Timer2D.init({
            name = messageTimerName(), waitTime = 2.0f32, oneShot = true
        });
        CanvasLayer2D.init({
            name = hudName(),
            children = scoreLabel :: message :: titleLine2 :: startButton :: messageTimer :: Nil
        })

    // ========================================================================
    // Score
    // ========================================================================

    pub def updateScore(score: Int32, scene: SceneTree.Node): SceneTree.Node =
        SceneTree.updateLabel(scoreLabelName(), ld -> {text = "${score}" | ld}, scene)

    // ========================================================================
    // Message
    // ========================================================================

    pub def showMessage(text: String, scene: SceneTree.Node): SceneTree.Node =
        scene
            |> SceneTree.updateLabel(messageName(), ld -> {text = text, visible = true | ld})
            |> SceneTree.startTimer(messageTimerName())

    pub def hideMessage(scene: SceneTree.Node): SceneTree.Node =
        SceneTree.updateLabel(messageName(), ld -> {visible = false | ld}, scene)

    // ========================================================================
    // Game Over flow
    // ========================================================================

    pub def showGameOver(scene: SceneTree.Node): SceneTree.Node =
        showMessage("Game Over", scene)

    def setNodePos(name: String, pos: Vec2D.Vec2, root: SceneTree.Node): SceneTree.Node =
        SceneTree.mapNode(name, node -> {
            let SceneTree.Node.MkNode(n, _, kind, ch) = node;
            SceneTree.Node.MkNode(n, pos, kind, ch)
        }, root)

    pub def showStartButton(scene: SceneTree.Node): SceneTree.Node =
        scene
            |> setNodePos(messageName(), {x = 240.0f32, y = 302.0f32})
            |> SceneTree.updateLabel(messageName(), ld -> {text = "Dodge the", visible = true | ld})
            |> SceneTree.updateLabel(titleLine2Name(), ld -> {text = "Creeps!", visible = true | ld})
            |> SceneTree.updateButton(startButtonName(), bd -> {visible = true | bd})

    pub def hideStartButton(scene: SceneTree.Node): SceneTree.Node =
        scene
            |> setNodePos(messageName(), {x = 240.0f32, y = 340.0f32})
            |> SceneTree.updateButton(startButtonName(), bd -> {visible = false | bd})
            |> SceneTree.updateLabel(titleLine2Name(), ld -> {visible = false | ld})
            |> hideMessage

}
