# Gerado por terreno/abc/build.py
extends RefCounted

const ITEMS = {
  "B001 Terra": {
    "id": "B001 Terra",
    "family": "B",
    "title": "Ajuste compacto 1×1 Terra",
    "version": "v01",
    "orientation": "Interior",
    "width": 32,
    "native": 2048,
    "origin": [
      0,
      0
    ],
    "textures": {
      "2": "res://terrain/abc/2/b001_terra.png",
      "4": "res://terrain/abc/4/b001_terra.png",
      "8": "res://terrain/abc/8/b001_terra.png"
    },
    "technical": "Geometria verificada"
  },
  "B001": {
    "id": "B001",
    "family": "B",
    "title": "Ajuste compacto 1×1",
    "version": "v01",
    "orientation": "Interior",
    "width": 32,
    "native": 2048,
    "origin": [
      0,
      0
    ],
    "textures": {
      "2": "res://terrain/abc/2/b001.png",
      "4": "res://terrain/abc/4/b001.png",
      "8": "res://terrain/abc/8/b001.png"
    },
    "technical": "Geometria verificada"
  },
  "B002 Terra": {
    "id": "B002 Terra",
    "family": "B",
    "title": "Ajuste compacto 2×2 Terra",
    "version": "v01",
    "orientation": "Interior",
    "width": 64,
    "native": 2048,
    "origin": [
      0,
      0
    ],
    "textures": {
      "2": "res://terrain/abc/2/b002_terra.png",
      "4": "res://terrain/abc/4/b002_terra.png",
      "8": "res://terrain/abc/8/b002_terra.png"
    },
    "technical": "Geometria verificada"
  },
  "B002": {
    "id": "B002",
    "family": "B",
    "title": "Ajuste compacto 2×2",
    "version": "v01",
    "orientation": "Interior",
    "width": 64,
    "native": 2048,
    "origin": [
      0,
      0
    ],
    "textures": {
      "2": "res://terrain/abc/2/b002.png",
      "4": "res://terrain/abc/4/b002.png",
      "8": "res://terrain/abc/8/b002.png"
    },
    "technical": "Geometria verificada"
  },
  "B003": {
    "id": "B003",
    "family": "B",
    "title": "Terra compactada 4×4",
    "version": "v01",
    "orientation": "Interior",
    "width": 128,
    "native": 2048,
    "origin": [
      0,
      0
    ],
    "textures": {
      "2": "res://terrain/abc/2/b003.png",
      "4": "res://terrain/abc/4/b003.png",
      "8": "res://terrain/abc/8/b003.png"
    },
    "technical": "Geometria verificada"
  },
  "B004": {
    "id": "B004",
    "family": "B",
    "title": "Rocha fraturada 4×4",
    "version": "v01",
    "orientation": "Interior",
    "width": 128,
    "native": 2048,
    "origin": [
      0,
      0
    ],
    "textures": {
      "2": "res://terrain/abc/2/b004.png",
      "4": "res://terrain/abc/4/b004.png",
      "8": "res://terrain/abc/8/b004.png"
    },
    "technical": "Geometria verificada"
  },
  "B005": {
    "id": "B005",
    "family": "B",
    "title": "Estratos geológicos 4×4",
    "version": "v01",
    "orientation": "Interior",
    "width": 128,
    "native": 2048,
    "origin": [
      0,
      0
    ],
    "textures": {
      "2": "res://terrain/abc/2/b005.png",
      "4": "res://terrain/abc/4/b005.png",
      "8": "res://terrain/abc/8/b005.png"
    },
    "technical": "Geometria verificada"
  },
  "B006": {
    "id": "B006",
    "family": "B",
    "title": "Raízes profundas 4×4",
    "version": "v01",
    "orientation": "Interior",
    "width": 128,
    "native": 2048,
    "origin": [
      0,
      0
    ],
    "textures": {
      "2": "res://terrain/abc/2/b006.png",
      "4": "res://terrain/abc/4/b006.png",
      "8": "res://terrain/abc/8/b006.png"
    },
    "technical": "Geometria verificada"
  },
  "B007": {
    "id": "B007",
    "family": "B",
    "title": "Terra compactada 8×8",
    "version": "v01",
    "orientation": "Interior",
    "width": 256,
    "native": 2048,
    "origin": [
      0,
      0
    ],
    "textures": {
      "2": "res://terrain/abc/2/b007.png",
      "4": "res://terrain/abc/4/b007.png",
      "8": "res://terrain/abc/8/b007.png"
    },
    "technical": "Geometria verificada"
  },
  "B008": {
    "id": "B008",
    "family": "B",
    "title": "Rocha fraturada 8×8",
    "version": "v01",
    "orientation": "Interior",
    "width": 256,
    "native": 2048,
    "origin": [
      0,
      0
    ],
    "textures": {
      "2": "res://terrain/abc/2/b008.png",
      "4": "res://terrain/abc/4/b008.png",
      "8": "res://terrain/abc/8/b008.png"
    },
    "technical": "Geometria verificada"
  },
  "B009": {
    "id": "B009",
    "family": "B",
    "title": "Estratos geológicos 8×8",
    "version": "v01",
    "orientation": "Interior",
    "width": 256,
    "native": 2048,
    "origin": [
      0,
      0
    ],
    "textures": {
      "2": "res://terrain/abc/2/b009.png",
      "4": "res://terrain/abc/4/b009.png",
      "8": "res://terrain/abc/8/b009.png"
    },
    "technical": "Geometria verificada"
  },
  "B010": {
    "id": "B010",
    "family": "B",
    "title": "Raízes profundas 8×8",
    "version": "v01",
    "orientation": "Interior",
    "width": 256,
    "native": 2048,
    "origin": [
      0,
      0
    ],
    "textures": {
      "2": "res://terrain/abc/2/b010.png",
      "4": "res://terrain/abc/4/b010.png",
      "8": "res://terrain/abc/8/b010.png"
    },
    "technical": "Geometria verificada"
  },
  "C001": {
    "id": "C001",
    "family": "C",
    "title": "Parede contínua",
    "version": "v01",
    "orientation": "E",
    "width": 128,
    "native": 2048,
    "origin": [
      -18.25,
      0
    ],
    "textures": {
      "2": "res://terrain/abc/2/c001.png",
      "4": "res://terrain/abc/4/c001.png",
      "8": "res://terrain/abc/8/c001.png"
    },
    "inset": 18.25,
    "ends": [
      19.75,
      12.375
    ],
    "samples": [
      19.75,
      17.56,
      21.88,
      15.12,
      16.12,
      18.0,
      22.19,
      23.25,
      25.25,
      17.12,
      16.69,
      18.44,
      20.81,
      20.69,
      17.12,
      14.0,
      12.38
    ],
    "spread": [
      -4.73,
      6.79
    ],
    "split_rows": 803,
    "pale_edge": 225,
    "technical": "Revisar borda"
  },
  "C002": {
    "id": "C002",
    "family": "C",
    "title": "Contorno erodido",
    "version": "v03",
    "orientation": "E",
    "width": 128,
    "native": 2048,
    "origin": [
      -19.44,
      0
    ],
    "textures": {
      "2": "res://terrain/abc/2/c002.png",
      "4": "res://terrain/abc/4/c002.png",
      "8": "res://terrain/abc/8/c002.png"
    },
    "inset": 19.44,
    "ends": [
      19.4375,
      12.3125
    ],
    "samples": [
      19.44,
      20.38,
      21.88,
      15.12,
      16.19,
      20.69,
      24.75,
      26.88,
      25.19,
      17.06,
      16.75,
      18.5,
      20.88,
      20.69,
      17.19,
      14.0,
      12.31
    ],
    "spread": [
      -5.86,
      6.5
    ],
    "split_rows": 287,
    "pale_edge": 321,
    "technical": "Revisar borda"
  },
  "C003": {
    "id": "C003",
    "family": "C",
    "title": "Parede para miolo",
    "version": "v01",
    "orientation": "E",
    "width": 128,
    "native": 2048,
    "origin": [
      -19.06,
      0
    ],
    "textures": {
      "2": "res://terrain/abc/2/c003.png",
      "4": "res://terrain/abc/4/c003.png",
      "8": "res://terrain/abc/8/c003.png"
    },
    "inset": 19.06,
    "ends": [
      19.5,
      12.375
    ],
    "samples": [
      19.5,
      20.38,
      21.94,
      15.12,
      16.12,
      18.06,
      22.19,
      23.25,
      25.19,
      17.06,
      16.75,
      18.5,
      20.88,
      20.69,
      17.19,
      14.06,
      12.38
    ],
    "spread": [
      -5.43,
      5.98
    ],
    "split_rows": 621,
    "pale_edge": 457,
    "technical": "Revisar borda"
  },
  "C004": {
    "id": "C004",
    "family": "C",
    "title": "Parede contínua",
    "version": "v01",
    "orientation": "E",
    "width": 256,
    "native": 2048,
    "origin": [
      -55.75,
      0
    ],
    "textures": {
      "2": "res://terrain/abc/2/c004.png",
      "4": "res://terrain/abc/4/c004.png",
      "8": "res://terrain/abc/8/c004.png"
    },
    "inset": 55.75,
    "ends": [
      38.625,
      48.5
    ],
    "samples": [
      38.62,
      41.75,
      50.0,
      37.5,
      39.75,
      52.12,
      57.88,
      65.12,
      67.12,
      66.25,
      58.75,
      56.12,
      62.75,
      65.38,
      56.38,
      52.75,
      48.5
    ],
    "spread": [
      -17.12,
      11.5
    ],
    "split_rows": 61,
    "pale_edge": 13,
    "technical": "Revisar borda"
  },
  "C005": {
    "id": "C005",
    "family": "C",
    "title": "Contorno erodido",
    "version": "v01",
    "orientation": "E",
    "width": 256,
    "native": 2048,
    "origin": [
      -54.12,
      0
    ],
    "textures": {
      "2": "res://terrain/abc/2/c005.png",
      "4": "res://terrain/abc/4/c005.png",
      "8": "res://terrain/abc/8/c005.png"
    },
    "inset": 54.12,
    "ends": [
      39.875,
      47.0
    ],
    "samples": [
      39.88,
      41.75,
      50.0,
      42.25,
      40.25,
      46.25,
      49.38,
      60.38,
      65.62,
      70.5,
      57.0,
      55.75,
      59.12,
      65.38,
      58.38,
      52.5,
      47.0
    ],
    "spread": [
      -13.62,
      15.26
    ],
    "split_rows": 541,
    "pale_edge": 35,
    "technical": "Revisar borda"
  },
  "C006": {
    "id": "C006",
    "family": "C",
    "title": "Parede para miolo",
    "version": "v01",
    "orientation": "E",
    "width": 256,
    "native": 2048,
    "origin": [
      -38.25,
      0
    ],
    "textures": {
      "2": "res://terrain/abc/2/c006.png",
      "4": "res://terrain/abc/4/c006.png",
      "8": "res://terrain/abc/8/c006.png"
    },
    "inset": 38.25,
    "ends": [
      39.0,
      24.75
    ],
    "samples": [
      39.0,
      40.88,
      43.88,
      30.25,
      32.25,
      36.12,
      44.5,
      46.62,
      50.38,
      34.25,
      33.5,
      37.0,
      41.75,
      41.38,
      34.38,
      28.12,
      24.75
    ],
    "spread": [
      -11.0,
      11.88
    ],
    "split_rows": 609,
    "pale_edge": 536,
    "technical": "Revisar borda"
  },
  "C007": {
    "id": "C007",
    "family": "C",
    "title": "Parede contínua",
    "version": "v02",
    "orientation": "O",
    "width": 128,
    "native": 1408,
    "origin": [
      23.32,
      0
    ],
    "textures": {
      "2": "res://terrain/abc/2/c007.png",
      "4": "res://terrain/abc/4/c007.png",
      "8": "res://terrain/abc/8/c007.png"
    },
    "crop": "terreno/abc/elyndor_c007_wall_4x4_v02.png",
    "x": 0,
    "inset": 23.32,
    "ends": [
      14.727272727272727,
      21.454545454545453
    ],
    "samples": [
      14.73,
      15.64,
      17.64,
      18.0,
      19.09,
      23.73,
      23.55,
      26.55,
      27.91,
      28.36,
      29.64,
      28.82,
      22.27,
      22.91,
      25.18,
      22.55,
      21.45
    ],
    "spread": [
      -8.05,
      6.32
    ],
    "split_rows": 192,
    "pale_edge": 1,
    "technical": "Revisar borda"
  },
  "C008": {
    "id": "C008",
    "family": "C",
    "title": "Contorno erodido",
    "version": "v02",
    "orientation": "O",
    "width": 128,
    "native": 1408,
    "origin": [
      24.45,
      0
    ],
    "textures": {
      "2": "res://terrain/abc/2/c008.png",
      "4": "res://terrain/abc/4/c008.png",
      "8": "res://terrain/abc/8/c008.png"
    },
    "crop": "terreno/abc/elyndor_c008_wall_4x4_v02.png",
    "x": 1408,
    "inset": 24.45,
    "ends": [
      15.727272727272727,
      17.272727272727273
    ],
    "samples": [
      15.73,
      16.36,
      18.73,
      22.36,
      27.45,
      26.27,
      23.55,
      26.0,
      29.82,
      37.09,
      33.45,
      30.36,
      24.27,
      24.09,
      26.64,
      19.09,
      17.27
    ],
    "spread": [
      -8.27,
      11.91
    ],
    "split_rows": 243,
    "pale_edge": 0,
    "technical": "Revisar borda"
  },
  "C009": {
    "id": "C009",
    "family": "C",
    "title": "Parede para miolo",
    "version": "v01",
    "orientation": "O",
    "width": 128,
    "native": 2048,
    "origin": [
      20.44,
      0
    ],
    "textures": {
      "2": "res://terrain/abc/2/c009.png",
      "4": "res://terrain/abc/4/c009.png",
      "8": "res://terrain/abc/8/c009.png"
    },
    "inset": 20.44,
    "ends": [
      12.375,
      18.25
    ],
    "samples": [
      12.38,
      13.38,
      15.31,
      15.75,
      17.0,
      21.75,
      21.81,
      24.25,
      26.06,
      25.75,
      26.75,
      22.12,
      20.19,
      21.5,
      22.06,
      19.5,
      18.25
    ],
    "spread": [
      -7.44,
      6.31
    ],
    "split_rows": 283,
    "pale_edge": 77,
    "technical": "Revisar borda"
  },
  "C010": {
    "id": "C010",
    "family": "C",
    "title": "Parede contínua",
    "version": "v02",
    "orientation": "O",
    "width": 256,
    "native": 1408,
    "origin": [
      46.64,
      0
    ],
    "textures": {
      "2": "res://terrain/abc/2/c010.png",
      "4": "res://terrain/abc/4/c010.png"
    },
    "crop": "terreno/abc/elyndor_c010_wall_8x8_v02.png",
    "x": 0,
    "inset": 46.64,
    "ends": [
      29.454545454545453,
      42.72727272727273
    ],
    "samples": [
      29.45,
      31.27,
      35.27,
      36.0,
      38.18,
      47.27,
      47.09,
      53.09,
      55.64,
      56.91,
      59.27,
      57.64,
      44.55,
      45.82,
      50.36,
      45.09,
      42.73
    ],
    "spread": [
      -16.09,
      12.63
    ],
    "split_rows": 193,
    "pale_edge": 9,
    "technical": "Revisar borda"
  },
  "C011": {
    "id": "C011",
    "family": "C",
    "title": "Contorno erodido",
    "version": "v02",
    "orientation": "O",
    "width": 256,
    "native": 1408,
    "origin": [
      48.91,
      0
    ],
    "textures": {
      "2": "res://terrain/abc/2/c011.png",
      "4": "res://terrain/abc/4/c011.png"
    },
    "crop": "terreno/abc/elyndor_c011_wall_8x8_v02.png",
    "x": 1408,
    "inset": 48.91,
    "ends": [
      31.272727272727273,
      34.54545454545455
    ],
    "samples": [
      31.27,
      32.73,
      37.45,
      44.55,
      54.91,
      52.55,
      47.09,
      51.82,
      59.64,
      74.18,
      66.91,
      60.73,
      48.55,
      48.18,
      53.27,
      38.18,
      34.55
    ],
    "spread": [
      -16.55,
      23.82
    ],
    "split_rows": 242,
    "pale_edge": 0,
    "technical": "Revisar borda"
  },
  "C012": {
    "id": "C012",
    "family": "C",
    "title": "Parede para miolo",
    "version": "v02",
    "orientation": "O",
    "width": 256,
    "native": 2048,
    "origin": [
      46.38,
      0
    ],
    "textures": {
      "2": "res://terrain/abc/2/c012.png",
      "4": "res://terrain/abc/4/c012.png",
      "8": "res://terrain/abc/8/c012.png"
    },
    "inset": 46.38,
    "ends": [
      28.625,
      36.375
    ],
    "samples": [
      28.62,
      32.25,
      34.25,
      41.88,
      41.25,
      44.12,
      43.38,
      47.0,
      53.38,
      60.5,
      63.5,
      60.12,
      51.25,
      48.38,
      49.0,
      41.25,
      36.38
    ],
    "spread": [
      -15.76,
      17.12
    ],
    "split_rows": 263,
    "pale_edge": 150,
    "technical": "Revisar borda"
  }
}
