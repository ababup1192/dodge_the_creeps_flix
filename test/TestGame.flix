// Tests for Dodge the Creeps — Game module

// ========================================================================
// Helper: Game effect handler for tests
// ========================================================================

def runOneFrame(state: Game.GameState, dt: Float32): Game.GameState =
    run {
        Game.updateGame(state)
    } with handler Game.Game {
        def getInitialState(k)       = k(state)
        def render(_scene, k)        = k(())
        def shouldClose(k)           = k(true)
        def getDeltaTime(k)          = k(dt)
        def isKeyPressed(_keyCode, k) = k(false)
    }

// ========================================================================
// Tests
// ========================================================================

@Test
def testInitGameCreatesScene(): Unit \ Assert =
    let state = Game.initGame(0, 0);
    let rootName = SceneTree.nodeName(state#scene);
    Assert.assertEq(expected = "Root", rootName)

@Test
def testUpdateGameNoInputPreservesScene(): Unit \ Assert =
    let state = Game.initGame(0, 0);
    let result = runOneFrame(state, 0.0f32);
    let playerPos = SceneTree.globalPosition("Player", result#scene) |> Option.getWithDefault(Vec2D.zero());
    Assert.assertEq(expected = 240.0f32, playerPos#x);
    Assert.assertEq(expected = 360.0f32, playerPos#y)
