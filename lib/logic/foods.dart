/// Original pixel-art food templates. Letters map to colour ids:
/// P purple, K pink, B blue, Y yellow, G green, O orange, R red, N brown;
/// '.' is empty. Listed roughly from smallest to largest.
library;

class FoodArt {
  const FoodArt(this.name, this.rows);
  final String name;
  final List<String> rows;
}

const foods = <FoodArt>[
  FoodArt('Cherries', [
    '.....GG.',
    '....G.N.',
    '...N..N.',
    '..N...N.',
    '.RR..RR.',
    'RRKR.RKR',
    'RRRR.RRR',
    '.RR...R.',
  ]),
  FoodArt('Berry Pop', [
    '...GG...',
    '..GGGG..',
    '.RRRRRR.',
    'RRYRRYRR',
    'RRRRRRRR',
    '.RYRRYR.',
    '..RRRR..',
    '...RR...',
  ]),
  FoodArt('Sunny Egg', [
    '..KKKK...',
    '.KKKKKKK.',
    'KKKYYYKKK',
    'KKYYOYYKK',
    'KKYYYYYKK',
    '.KKYYYKK.',
    '..KKKKK..',
    '...KK....',
  ]),
  FoodArt('Apple', [
    '....N.....',
    '....NGG...',
    '..RRNRRR..',
    '.RRRRRRRR.',
    'RRKRRRRRRR',
    'RKRRRRRRRR',
    'RRRRRRRRRR',
    '.RRRRRRRR.',
    '..RRRRRR..',
    '...RR.RR..',
  ]),
  FoodArt('Mushroom', [
    '...RRRR...',
    '.RRYRRRRR.',
    'RRRRRRYRRR',
    'RYRRRRRRRR',
    'RRRRYRRRYR',
    '..NNNNNN..',
    '...YYYY...',
    '...YYYY...',
    '..YYYYYY..',
  ]),
  FoodArt('Carrot', [
    '......GG.G',
    '.....GGGG.',
    '....OOGG..',
    '...OOOO...',
    '..OOONO...',
    '..OOOO....',
    '.ONOO.....',
    '.OOO......',
    'OOO.......',
    'OO........',
  ]),
  FoodArt('Donut', [
    '...KKKKK...',
    '.KKPKKKYKK.',
    'KKKKKBKKKKK',
    'KYKKNNNKKPK',
    'KKKNN.NNKKK',
    'NKKN...NKKN',
    'NNKNN.NNKNN',
    '.NNNNNNNNN.',
    '..NNNNNNN..',
  ]),
  FoodArt('Pear', [
    '.....N....',
    '.....NGG..',
    '....YYY...',
    '...YYYYY..',
    '...YYYYY..',
    '..YYYYYYY.',
    '.YYGYYYYYY',
    '.YYYYYYYYY',
    '.YYYYYYYYY',
    '..YYYYYYY.',
    '...YYYYY..',
  ]),
  FoodArt('Ice Cream', [
    '....KKK....',
    '...KKKKK...',
    '..KKRKKKK..',
    '..BBBBBBB..',
    '.BBBBPBBBB.',
    '.KKKKKKKKK.',
    '..OYOYOYO..',
    '..YOYOYOY..',
    '...OYOYO...',
    '....YOY....',
    '.....O.....',
  ]),
  FoodArt('Cupcake', [
    '.....R......',
    '....KKKK....',
    '..KKKKKKKK..',
    '.KKYKKKBKKK.',
    'KKKKKKKKKKKK',
    'KPKKKKYKKKPK',
    '.PPPPPPPPPP.',
    '.PBPBPBPBPB.',
    '..PBPBPBPB..',
    '..PPPPPPPP..',
  ]),
  FoodArt('Watermelon', [
    'GGGGGGGGGGGG',
    'GKKKKKKKKKKG',
    '.GKRRRRRRKG.',
    '.GKRNRRNRKG.',
    '..GRRRRRRG..',
    '..GKRRNRKG..',
    '...GRRRRG...',
    '...GKRRKG...',
    '....GRRG....',
    '.....GG.....',
  ]),
  FoodArt('Pizza', [
    'NNNNNNNNNNNN',
    'NYYYYYYYYYYN',
    '.YRYYYYGYRY.',
    '.YYYYRYYYY..',
    '..YGYYYYRY..',
    '..YYYRYYY...',
    '...YRYYGY...',
    '...YYYYY....',
    '....YRY.....',
    '....YYY.....',
    '.....Y......',
  ]),
  FoodArt('Burger', [
    '....OOOOO....',
    '..OOYOOOOYO..',
    '.OOOOOOYOOOO.',
    'OOYOOOOOOOYOO',
    'GGGGGGGGGGGGG',
    'RRRRRRRRRRRRR',
    'YYYYYYYYYYYYY',
    'NNNNNNNNNNNNN',
    'NNNNNNNNNNNNN',
    '.OOOOOOOOOOO.',
    '..OOOOOOOOO..',
  ]),
  FoodArt('Candy', [
    'K...........K',
    'KK.........KK',
    'KKK.PPPPP.KKK',
    'KKKPPBPPYPKKK',
    'KKPPPPPPPPPKK',
    'KKKPYPPPBPKKK',
    'KKK.PPPPP.KKK',
    'KK.........KK',
    'K...........K',
  ]),
  FoodArt('Layer Cake', [
    '.....R.R.....',
    '.....Y.Y.....',
    '...KKKKKKKK..',
    '..KKKPKKKPKK.',
    '..BBBBBBBBBB.',
    '..KKKKKKKKKK.',
    '..NNNNNNNNNN.',
    '..KKKKKKKKKK.',
    '..BBBBBBBBBB.',
    '..NNNNNNNNNN.',
    'PPPPPPPPPPPPPP',
  ]),
  FoodArt('Banana Split', [
    '..R....R....R.',
    '.KKK..YYY..BBB',
    'KKKKKYYYYYBBBB',
    'KKKKKYYYYYBBBB',
    'YYYYYYYYYYYYYY',
    'OYYYYYYYYYYYYO',
    'BBBBBBBBBBBBBB',
    '.BBBBBBBBBBBB.',
    '..BBBBBBBBBB..',
    '....BBBBBB....',
  ]),
  FoodArt('Sushi Roll', [
    '...GGGGGGGG...',
    '.GGGGGGGGGGGG.',
    'GGGKKKKKKKKGGG',
    'GGKKOOOOOOKKGG',
    'GGKKOOOOOOKKGG',
    'GGKKOOOOOOKKGG',
    'GGGKKKKKKKKGGG',
    '.GGGGGGGGGGGG.',
    '...GGGGGGGG...',
  ]),
  FoodArt('Fruit Bowl', [
    '...R..YY..O...',
    '..RRRYYYYOOO..',
    '.RRKRYYYYOOOO.',
    'GRRRRYYYYOOOOG',
    'GGRRGGYYGGOOGG',
    'BBBBBBBBBBBBBB',
    '.BBPBBBBBBPBB.',
    '..BBBBBBBBBB..',
    '...BBBBBBBB...',
    '....PPPPPP....',
  ]),
];

const _letters = 'PKBYGORN';

/// Parses a template into a padded grid of colour ids (-1 = empty).
({int width, int height, List<int> cells}) parseFood(FoodArt art, {bool mirror = false}) {
  final w = art.rows.map((r) => r.length).reduce((a, b) => a > b ? a : b);
  final h = art.rows.length;
  final cells = List<int>.filled(w * h, -1);
  for (var r = 0; r < h; r++) {
    final row = art.rows[r].padRight(w, '.');
    for (var c = 0; c < w; c++) {
      final id = _letters.indexOf(row[c]);
      cells[r * w + (mirror ? w - 1 - c : c)] = id;
    }
  }
  return (width: w, height: h, cells: cells);
}
