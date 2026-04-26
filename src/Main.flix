// Dodge the Creeps — tile-based game in Flix

def main(): Unit \ IO =
    println("Dodge the Creeps");
    discard run { Game.startGame() } with LwjglLayer.withLwjgl;
    println("Game ended.")
