// Tests for HUD — score display, message, start button

// ========================================================================
// HUD Structure
// ========================================================================

@Test
def testHUDBuildStructure(): Unit \ Assert =
    let hud = HUDScene.buildHUD();
    Assert.assertTrue(not Option.isEmpty(SceneTree.findNode(HUDScene.scoreLabelName(), hud)));
    Assert.assertTrue(not Option.isEmpty(SceneTree.findNode(HUDScene.messageName(), hud)));
    Assert.assertTrue(not Option.isEmpty(SceneTree.findNode(HUDScene.startButtonName(), hud)));
    Assert.assertTrue(not Option.isEmpty(SceneTree.findNode(HUDScene.messageTimerName(), hud)))

// ========================================================================
// Score
// ========================================================================

@Test
def testUpdateScore(): Unit \ Assert =
    let hud = HUDScene.buildHUD();
    let root = SceneTree.node2D("Root", Vec2D.zero(), hud :: Nil);
    let updated = HUDScene.updateScore(42, root);
    match SceneTree.findNode(HUDScene.scoreLabelName(), updated) {
        case Some(node) => match SceneTree.nodeKind(node) {
            case SceneTree.NodeKind.Label(ld) => Assert.assertEq(expected = "42", ld#text)
            case _ => Assert.assertTrue(false)
        }
        case None => Assert.assertTrue(false)
    }

// ========================================================================
// Message
// ========================================================================

@Test
def testShowMessage(): Unit \ Assert =
    let hud = HUDScene.buildHUD();
    let root = SceneTree.node2D("Root", Vec2D.zero(), hud :: Nil);
    let updated = HUDScene.showMessage("Hello", root);
    match SceneTree.findNode(HUDScene.messageName(), updated) {
        case Some(node) => match SceneTree.nodeKind(node) {
            case SceneTree.NodeKind.Label(ld) =>
                Assert.assertTrue(ld#visible);
                Assert.assertEq(expected = "Hello", ld#text)
            case _ => Assert.assertTrue(false)
        }
        case None => Assert.assertTrue(false)
    }

@Test
def testHideMessage(): Unit \ Assert =
    let hud = HUDScene.buildHUD();
    let root = SceneTree.node2D("Root", Vec2D.zero(), hud :: Nil);
    let shown = HUDScene.showMessage("Hello", root);
    let hidden = HUDScene.hideMessage(shown);
    match SceneTree.findNode(HUDScene.messageName(), hidden) {
        case Some(node) => match SceneTree.nodeKind(node) {
            case SceneTree.NodeKind.Label(ld) => Assert.assertFalse(ld#visible)
            case _ => Assert.assertTrue(false)
        }
        case None => Assert.assertTrue(false)
    }

// ========================================================================
// Start Button
// ========================================================================

@Test
def testShowStartButton(): Unit \ Assert =
    let hud = HUDScene.buildHUD();
    let root = SceneTree.node2D("Root", Vec2D.zero(), hud :: Nil);
    let updated = HUDScene.showStartButton(root);
    match SceneTree.findNode(HUDScene.startButtonName(), updated) {
        case Some(node) => match SceneTree.nodeKind(node) {
            case SceneTree.NodeKind.Button(bd) => Assert.assertTrue(bd#visible)
            case _ => Assert.assertTrue(false)
        }
        case None => Assert.assertTrue(false)
    }

@Test
def testHideStartButton(): Unit \ Assert =
    let hud = HUDScene.buildHUD();
    let root = SceneTree.node2D("Root", Vec2D.zero(), hud :: Nil);
    let shown = HUDScene.showStartButton(root);
    let hidden = HUDScene.hideStartButton(shown);
    match SceneTree.findNode(HUDScene.startButtonName(), hidden) {
        case Some(node) => match SceneTree.nodeKind(node) {
            case SceneTree.NodeKind.Button(bd) => Assert.assertFalse(bd#visible)
            case _ => Assert.assertTrue(false)
        }
        case None => Assert.assertTrue(false)
    }

// ========================================================================
// MainScene includes HUD
// ========================================================================

@Test
def testMainSceneHasHUD(): Unit \ Assert =
    let scene = MainScene.buildInitialScene();
    Assert.assertTrue(not Option.isEmpty(SceneTree.findNode(HUDScene.hudName(), scene)))
