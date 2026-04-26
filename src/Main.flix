// Dodge the Creeps — tile-based game in Flix

def main(): Unit \ IO =
    println("Dodge the Creeps");
    discard run { 
        Game.startGame() 
    } with LwjglLayer.withLwjgl 
      with Math.Random.runWithIO;
    println("Game ended.")
