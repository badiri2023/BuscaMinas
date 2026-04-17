import 'dart:io';
import 'dart:math';

const int FILES = 6;
const int COLUMNES = 10;

class Casella {
  bool esMina = false;
  bool descoberta = false;
  bool teBandera = false;
}

enum Vista { 
  menu, 
  joc, 
  sortir 
}

late List<List<Casella>> tauler;
Vista vistaActual = Vista.menu;

bool trampesActivades = false;
bool esPrimeraJugada = true;
int tirades = 0;
bool jocAcabat = false;

// MENÚ PRINCIPAL
void main() {
  while (vistaActual != Vista.sortir) {
    if (vistaActual == Vista.menu) {
      mostrarMenu();
    } else {
      if (vistaActual == Vista.joc) {
        iniciarJoc();
      }
    }
  }
}

// Muestra las opciones iniciales y lee lo que elige el usuario
void mostrarMenu() {
  print('\n====================');
  print('    BUSCA MINAS     ');
  print('====================');
  print('1) Iniciar partida');
  print('2) Cerrar');
  stdout.write('\nOpcion: ');

  String? opcio = stdin.readLineSync();

  if (opcio == '1') {
    vistaActual = Vista.joc;
  } else {
    if (opcio == '2') {
      print('Cerrando juego');
      vistaActual = Vista.sortir;
    } else {
      print('Opcion invalida fuera de rango');
    }
  }
}


// Prepara el tablero vacío y mantiene el bucle de turnos hasta que acabe la partida
void iniciarJoc() {
  trampesActivades = false;
  esPrimeraJugada = true;
  tirades = 0;
  jocAcabat = false;
  crearTauler();
  
  while (!jocAcabat && vistaActual == Vista.joc) {
    mostrarTauler(mostrarMinesFinal: false);
    demanarIProcessarComanda();
    comprovarVictoria();
  }
}

// Comprueba si hemos destapado todas las casillas seguras para darnos la victoria
void comprovarVictoria() {
  if (jocAcabat) {
    return;
  }

  int casellesDescobertes = 0;

  for (int i = 0; i < FILES; i++) {
    for (int j = 0; j < COLUMNES; j++) {
      if (tauler[i][j].descoberta) {
        casellesDescobertes++;
      }
    }
  }
  
  int casellesTotals = FILES * COLUMNES;
  // 8 es el número de minas que ponemos
  int casellesSegures = casellesTotals - 8; 

  if (casellesDescobertes == casellesSegures) {
    finalitzarPartida(victoria: true);
  }
}

// Muestra el tablero al descubierto, da el mensaje final y vuelve al menú
void finalitzarPartida({required bool victoria}) {
  mostrarTauler(mostrarMinesFinal: true);
  
  if (victoria) {
    print('\nFelicidades, has sobrevivido');
  } else {
    print('\nMina!!!! has muerto en mil pedazos');
  }
  
  print('Número de tirades: $tirades');
  
  jocAcabat = true;
  vistaActual = Vista.menu;
}


// Crea el tablero
void crearTauler() {
  tauler = List.generate(FILES, (i) {
    return List.generate(COLUMNES, (j) {
      return Casella();
    });
  });
}

// Coloca las minas aleatoriamente, asegurándose de dejar limpia la zona del primer clic
void posarMines(int primerX, int primerY) {
  final random = Random();
  
  List<List<int>> quadrants = [
    [0, 2, 0, 4], 
    [0, 2, 5, 9],
    [3, 5, 0, 4], 
    [3, 5, 5, 9]
  ];

  for (var quadrat in quadrants) {
    int minesPosades = 0;
    
    while (minesPosades < 2) {
      int r = quadrat[0] + random.nextInt(quadrat[1] - quadrat[0] + 1);
      int c = quadrat[2] + random.nextInt(quadrat[3] - quadrat[2] + 1);
      
      // Verificamos si la posición aleatoria está pegada a nuestro primer clic
      bool enAreaProtegida = false;
      if (r >= primerX - 1 && r <= primerX + 1 && c >= primerY - 1 && c <= primerY + 1) {
        enAreaProtegida = true;
      }

      // Solo ponemos la mina si no cae en el área protegida y si la casilla está vacía
      if (!enAreaProtegida) {
        if (!tauler[r][c].esMina) {
          tauler[r][c].esMina = true;
          minesPosades++;
        }
      }
    }
  }
}

// Imprime el estado actual del juego en la pantalla del terminal
void mostrarTauler({required bool mostrarMinesFinal}) {
  print('');
// Construimos la cabecera principal con espacios
  String cabecera = '   ';
  
  for (int c = 0; c < COLUMNES; c++) {
    cabecera = cabecera + ' ' + c.toString() + ' ';
  }

  if (trampesActivades) {
    if (!mostrarMinesFinal) {
      cabecera = cabecera + '      ';
      
      for (int c = 0; c < COLUMNES; c++) {
        cabecera = cabecera + ' ' + c.toString() + ' ';
      }
    }
  }
  
  print(cabecera);

  // Construimos y mostramos cada fila
  for (int i = 0; i < FILES; i++) {
    String lletraFila = String.fromCharCode('A'.codeUnitAt(0) + i);
    String linia = ' ' + lletraFila + ' '; 
    
    // Generar el tablero izquierdo con espacios entre cada casilla
    for (int j = 0; j < COLUMNES; j++) {
       String caracter = obtenirCaracterCasella(i, j, mostrarMinesFinal, false);
       linia = linia + ' ' + caracter + ' '; 
    }

    // Generar el tablero derecho (trampas) con espacios
    if (trampesActivades) {
      if (!mostrarMinesFinal) {
        linia = linia + '    ' + lletraFila + ' '; 
        
        for (int j = 0; j < COLUMNES; j++) {
          String caracter = obtenirCaracterCasella(i, j, false, true);
          linia = linia + ' ' + caracter + ' '; 
        }
      }
    }
    
    print(linia);
  }
  
  print('');
}
// Decide qué símbolo exacto debe dibujarse para una casilla concreta
String obtenirCaracterCasella(int r, int c, bool mostrarMinesFinal, bool esModeTrampa) {
  var casella = tauler[r][c];

  if (mostrarMinesFinal || esModeTrampa) {
    if (casella.esMina) {
      return '*';
    }
    
    int mines = comptaMinesAdjacents(r, c);
    if (mines == 0) {
      return ' ';
    } else {
      return mines.toString();
    }
  }
  if (casella.teBandera) {
    return '#';
  }
  if (!casella.descoberta) {
    return '·';
  }
  
  int mines = comptaMinesAdjacents(r, c);
  if (mines == 0) {
    return ' ';
  } else {
    return mines.toString();
  }
}
// comandos
void demanarIProcessarComanda() {
  String input = '';
  while (input.isEmpty) {
    stdout.write('Escriu una comanda: ');
    String? inputBrut = stdin.readLineSync();

    if (inputBrut == null) {
      print('\nSaliendo al menú principal');
      exit(0);
    }
    input = inputBrut.trim().toUpperCase();
  }

  List<String> parts = input.split(RegExp(r'\s+'));
  String comanda = parts[0];

  if (comanda == 'HELP' || comanda == 'AJUDA') {
    print('\n--- COMANDES ---');
    print('X, Y (ex: C3) -> Destapa casella');
    print('X, Y flag/bandera -> Posa/treu bandera (ex: C3 FLAG)');
    print('cheat / trampes -> Mostra/amaga el tauler de mines');
    print('help / ajuda -> Mostra aquest missatge');
    print('sortir -> Torna al menú principal');
    return;
  }

  if (comanda == 'CHEAT' || comanda == 'TRAMPES') {
    trampesActivades = !trampesActivades;
    return;
  }
  if (comanda == 'SORTIR') {
    vistaActual = Vista.menu;
    return;
  }

  if (comanda.length >= 2) {
    int r = comanda.codeUnitAt(0) - 'A'.codeUnitAt(0);
    String numeroString = comanda.substring(1);
    int c = int.tryParse(numeroString) ?? -1;

    if (r >= 0 && r < FILES && c >= 0 && c < COLUMNES) {
      bool esAccioBandera = false;
      if (parts.length > 1) {
        if (parts[1] == 'FLAG' || parts[1] == 'BANDERA') {
          esAccioBandera = true;
        }
      }
      if (esAccioBandera) {
        if (!tauler[r][c].descoberta) {
          tauler[r][c].teBandera = !tauler[r][c].teBandera;
        } else {
          print('No pots posar bandera en una casella ja descoberta.');
        }
      } else {
        tirades++;
        bool explota = destapaCasella(tauler, r, c, esPrimeraJugada, true);
        esPrimeraJugada = false;

        if (explota) {
          finalitzarPartida(victoria: false);
        }
      }
    } else {
      print('Coordenades fora de rang.');
    }
  } else {
    print('Comanda invàlida. Escriu "help" per veure les opcions.');
  }
}
// Procesa el clic en una casilla, si es el primer clic, crea las minas.
bool destapaCasella(List<List<Casella>> t, int x, int y, bool primeraJugada, bool jugadaUsuari) {
  if (x < 0 || x >= FILES || y < 0 || y >= COLUMNES) {
    return false;
  }
  if (t[x][y].descoberta) {
    return false;
  }
  if (t[x][y].teBandera) {
    if (jugadaUsuari) {
      print('\nAtencion hay una mina aquí!!');
    }
    return false;
  }
  if (jugadaUsuari) {
    if (t[x][y].teBandera) {
      t[x][y].teBandera = false;
    }
  }
  // Si es la primera jugada, colocamos las minas
  if (primeraJugada) {
    if (jugadaUsuari) {
      posarMines(x, y); 
    }
  }
  if (t[x][y].esMina) {
    if (jugadaUsuari) {
      return true; 
    } else {
      return false;
    }
  }

  int numMines = comptaMinesAdjacents(x, y);
  t[x][y].descoberta = true;

  if (numMines == 0) {
    for (int dx = -1; dx <= 1; dx++) {
      for (int dy = -1; dy <= 1; dy++) {
        if (dx != 0 || dy != 0) {
          destapaCasella(t, x + dx, y + dy, false, false);
        }
      }
    }
  }
  return false; 
}

// Revisa las 8 casillas de alrededor para contar cuántas minas hay cerca
int comptaMinesAdjacents(int x, int y) {
  int count = 0;
  
  for (int dx = -1; dx <= 1; dx++) {
    for (int dy = -1; dy <= 1; dy++) {
      int nx = x + dx;
      int ny = y + dy;
      if (nx >= 0 && nx < FILES && ny >= 0 && ny < COLUMNES) {
        if (tauler[nx][ny].esMina) {
          count++;
        }
      }
    }
  }
  
  return count;
}
