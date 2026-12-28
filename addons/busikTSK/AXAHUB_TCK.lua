-- busikTSK / Garage 7.6  •  AXAHUB API 9
-- Выбери транспорт, нажми «Сесть». E — выход / посадка рядом с транспортом.
-- Самолёт: W/S — тяга и тормоз, A/D — курс, Space/Ctrl — вверх и вниз.
-- E в воздухе — прыжок с парашютом.
-- Звук: G — клаксон бусика. H остаётся за AXAHUB. Громкость аддона сохраняется в гараже.
-- Герань: F рядом с установкой → R. Мышь — курс, ПКМ — курсор, Q — горизонт. C — вид, V — помехи, X — выход.
-- FPV: W/S — тяга, A/D — боковое движение, Space/Ctrl — высота, Q — тормоз.
-- 1 / 2 — АК / РПГ. ЛКМ — огонь, ПКМ / Z — 2×, C — вид, R — смена магазина, X — убрать.
-- Бусик: Ctrl в повороте — занос. Питбайк: Ctrl + W — свеча. E — выйти.
-- Синхронизация по кнопке для участников 7.6 на одном сервере. Для полёта нужны разрешённые игрой перемещения персонажа.
-- GLB 3837551058b5898614f194c9416fe342002f2112. При отсутствии сети и кэша
-- используется встроенная геометрия фургона. Биплан работает автономно.
local V, CF, A = Vector3.new, CFrame.new, CFrame.Angles
local rgb, material = Color3.fromRGB, Enum.Material
local smooth,metal,neon=material.SmoothPlastic,material.Metal,material.Neon
local pi,clamp,abs=math.pi,math.clamp,math.abs
local ZERO,UP=V(0,0,0),V(0,1,0)
local black,ink,bulb=rgb(12,15,20),rgb(241,244,249),rgb(255,246,218)
local chrome,red=rgb(199,211,217),rgb(163,24,30)
local function make(class,parent,props)
    local obj=Instance.new(class)
    for k,v in pairs(props) do obj[k]=v end
    obj.Parent=parent
    return obj
end

-- node, primitive (1-based), shape, vertex indices in POSITION (0-based), part name.
-- B = box, W = wedge, C = cylinder. No baked coordinates in this table.
local map=[==[
1 1 B 1 14 4 11 Frame
1 2 B 2 12 5 11 Pan
1 3 C 0 49 25 -1 Axle
1 1 C 25 96 61 -1 Wheel well
1 1 C 169 240 205 -1 Wheel well
1 3 C 97 145 120 -1 Axle
1 1 C 313 384 348 -1 Wheel well
1 1 C 456 529 493 -1 Wheel well
1 4 B 1 12 5 10 Skirt
1 2 B 24 37 29 33 Rocker
1 5 B 2 13 5 10 Rub strip
1 1 B 601 614 603 611 Lower lip
1 4 B 25 37 27 35 Skirt
1 2 B 48 61 51 59 Rocker
1 5 B 26 38 27 35 Rub strip
1 1 B 626 636 627 634 Lower lip
1 4 B 50 61 141 57 Skirt
1 2 B 73 86 77 82 Rocker
1 5 B 49 62 53 57 Rub strip
1 1 B 649 660 651 659 Lower lip
1 4 W 8 20 75 74 Arch shoulder
1 5 B 74 85 75 83 Fender lip
1 5 B 98 108 100 105 Fender lip
1 5 B 121 132 123 130 Fender lip
1 5 B 144 156 147 153 Fender lip
1 5 B 168 182 172 179 Fender lip
1 1 B 674 684 677 681 Splash guard
1 4 W 41 27 94 91 Arch shoulder
1 5 B 193 205 196 201 Fender lip
1 5 B 216 230 220 227 Fender lip
1 5 B 241 253 244 251 Fender lip
1 5 B 266 277 269 275 Fender lip
1 5 B 290 300 293 298 Fender lip
1 1 B 696 710 700 706 Splash guard
1 4 W 30 125 111 110 Arch shoulder
1 5 B 314 326 317 321 Fender lip
1 5 B 336 348 341 347 Fender lip
1 5 B 361 372 363 370 Fender lip
1 5 B 386 396 389 393 Fender lip
1 5 B 410 420 412 417 Fender lip
1 1 B 722 733 725 731 Splash guard
1 4 W 132 141 131 126 Arch shoulder
1 5 B 434 445 437 442 Fender lip
1 5 B 456 468 460 466 Fender lip
1 5 B 482 492 484 490 Fender lip
1 5 B 504 517 509 514 Fender lip
1 5 B 529 540 533 539 Fender lip
1 1 B 746 758 747 753 Splash guard
1 4 B 145 157 149 153 Cargo
1 4 B 168 182 173 179 Nose
1 4 B 192 206 197 201 Cab
1 4 W 223 231 221 173 Bonnet
1 4 W 241 249 237 234 Pillars
1 2 B 97 110 101 106 Roof gutter
1 6 B 2 13 5 11 Roof return
1 4 B 253 266 257 261 Roof
1 4 W 283 292 280 277 Roof bevel
1 2 B 122 133 125 129 Drain
1 6 B 25 36 28 35 Pressed rib
1 6 B 49 61 51 57 Pressed rib
1 6 B 72 84 75 82 Pressed rib
1 4 W 300 309 297 294 Roof bevel
1 2 B 146 157 148 153 Drain
1 6 B 98 108 99 105 Pressed rib
1 6 B 120 134 125 130 Pressed rib
1 6 B 144 156 148 155 Pressed rib
1 4 W 320 329 316 312 Roof cap
1 4 W 337 347 333 331 Roof cap
1 1 B 770 782 771 779 Front seal
1 7 B 1 12 5 11 Windscreen
1 8 B 2 14 5 9 Sun strip
1 5 B 553 565 556 563 Scuttle
1 4 B 348 362 351 357 Hood skin
1 6 B 170 180 171 177 Hood center
1 6 B 194 205 195 201 A pillar
1 2 B 168 181 171 178 Bonnet crease
1 1 B 794 804 795 802 Wiper
1 1 B 816 830 821 826 Wiper arm
1 1 B 840 853 844 849 Side rubber
1 1 W 872 880 868 866 Quarter rubber
1 7 B 24 36 27 35 Side glass
1 7 W 24 36 27 48 Quarter glass
1 9 B 1 13 5 9 Window trim
1 8 B 24 36 28 33 Division bar
1 10 B 1 12 5 9 Beltline
1 2 B 193 204 197 203 B pillar
1 1 B 882 895 885 893 Shut line
1 1 B 906 918 910 915 Door handle
1 10 B 26 36 28 33 Grip
1 1 B 932 944 933 939 Arm
1 2 B 217 228 220 227 Mirror case
1 2 B 240 252 244 249 Cap
1 5 B 577 588 581 587 Mirror tip
1 5 B 602 612 604 610 Mirror cap
1 11 B 1 14 3 11 Mirror
1 12 B 0 12 5 11 Convex
1 13 B 1 14 4 9 Repeater
1 1 B 954 966 959 965 Slider
1 2 B 266 277 269 273 Track
1 2 B 288 300 291 297 Recess
1 2 B 312 325 317 323 Rear seam
1 13 B 26 36 27 35 Side marker
1 13 B 48 62 51 58 Side marker
1 2 B 338 350 340 346 Lower channel
1 5 B 626 636 629 635 Step trim
1 1 B 980 990 983 989 Cab vent
1 10 B 48 61 51 58 Louvre
1 10 B 73 85 75 82 Louvre
1 10 B 97 109 101 105 Louvre
1 14 B 1 14 5 10 Letter
1 14 B 26 36 28 33 Letter
1 14 B 48 62 53 59 Letter
1 14 B 72 85 75 83 Letter
1 14 B 98 108 100 107 Letter
1 14 B 122 132 123 130 Letter
1 14 B 144 156 147 155 Letter
1 14 B 170 181 173 177 Letter
1 14 B 194 206 196 201 Letter
1 6 B 216 229 220 225 A pillar
1 2 B 361 374 365 371 Bonnet crease
1 1 B 1002 1015 1007 1012 Wiper
1 1 B 1028 1039 1031 1037 Wiper arm
1 1 B 1050 1064 1055 1061 Side rubber
1 1 W 1082 1089 1079 1075 Quarter rubber
1 7 B 66 80 71 77 Side glass
1 7 W 66 80 71 90 Quarter glass
1 9 B 24 38 28 33 Window trim
1 8 B 50 60 51 57 Division bar
1 10 B 121 134 125 129 Beltline
1 2 B 385 397 387 393 B pillar
1 1 B 1093 1106 1096 1101 Shut line
1 1 B 1118 1128 1121 1125 Door handle
1 10 B 146 156 149 155 Grip
1 1 B 1140 1153 1144 1149 Arm
1 2 B 408 420 411 418 Mirror case
1 2 B 433 444 437 443 Cap
1 5 B 650 661 653 658 Mirror tip
1 5 B 672 685 675 682 Mirror cap
1 11 B 25 36 28 33 Mirror
1 12 B 24 38 29 35 Convex
1 13 B 72 84 76 82 Repeater
1 1 B 1166 1178 1167 1174 Slider
1 2 B 458 468 460 465 Track
1 2 B 482 494 485 491 Recess
1 2 B 506 516 508 513 Rear seam
1 13 B 96 108 100 107 Side marker
1 13 B 120 134 123 130 Side marker
1 2 B 529 542 531 538 Lower channel
1 5 B 697 708 699 705 Step trim
1 1 B 1188 1200 1192 1197 Cab vent
1 10 B 169 181 172 178 Louvre
1 10 B 194 206 197 203 Louvre
1 10 B 216 228 219 227 Louvre
1 14 B 218 230 221 226 Letter
1 14 B 241 254 243 249 Letter
1 14 B 264 276 267 274 Letter
1 14 B 288 301 292 297 Letter
1 14 B 314 326 315 322 Letter
1 14 B 336 348 341 345 Letter
1 14 B 360 374 364 369 Letter
1 14 B 386 397 389 395 Letter
1 14 B 409 420 411 417 Letter
1 4 B 374 384 377 381 Front panel
1 1 B 1212 1225 1215 1222 Upper grille
1 12 B 50 61 51 59 Grille slat
1 12 B 72 84 75 83 Grille slat
1 12 B 98 110 99 106 Grille slat
1 12 B 120 133 124 130 Grille slat
1 15 B 1 12 5 11 Grille header
1 15 B 26 38 27 33 Badge trim
1 16 B 1 14 5 11 Badge
1 14 B 433 445 437 441 Badge mark
1 14 B 456 469 460 465 Badge mark
1 14 B 482 494 485 490 Badge mark
1 5 B 722 734 725 730 Front bumper
1 17 B 1 14 5 11 Impact strip
1 1 B 1238 1250 1239 1246 Intake
1 1 B 1260 1272 1264 1269 Front splitter
1 5 B 746 756 749 753 Intake fin
1 5 B 768 781 771 778 Intake fin
1 5 B 794 804 797 802 Intake fin
1 1 B 1284 1298 1289 1294 Light frame
1 12 B 144 156 149 153 Reflector
1 9 B 49 60 51 59 Upper lens
1 18 B 2 14 5 9 Running light
1 18 B 24 38 27 34 Projector
1 13 B 145 158 147 154 Indicator
1 10 B 242 254 245 250 Wrap
1 13 B 169 180 171 179 Wrap indicator
1 5 B 818 829 820 825 Bumper end
1 5 W 847 855 843 840 Front corner
1 1 B 1310 1320 1311 1317 Fog socket
1 18 C 49 96 73 -1 Fog light
1 1 B 1333 1346 1337 1343 Light frame
1 12 B 169 180 171 178 Reflector
1 9 B 74 85 77 82 Upper lens
1 18 B 145 158 147 154 Running light
1 18 B 170 180 173 177 Projector
1 13 B 192 204 197 203 Indicator
1 10 B 264 278 269 274 Wrap
1 13 B 216 228 219 226 Wrap indicator
1 5 B 858 872 861 867 Bumper end
1 5 W 888 897 885 884 Front corner
1 1 B 1356 1368 1361 1367 Fog socket
1 18 C 193 240 217 -1 Fog light
1 1 B 1381 1392 1383 1391 Plate frame
1 14 B 505 516 507 515 AX 0681
1 19 B 0 13 3 11 Band
1 20 B 0 13 3 11 Band
1 2 B 553 565 557 563 Rear sill
1 5 B 900 912 905 909 Rear bumper
1 5 B 926 938 929 935 Rear bumper return
1 5 W 955 965 953 949 Rear corner
1 5 B 966 978 971 977 Rear bumper return
1 5 W 997 1005 995 991 Rear corner
1 1 B 1589 1602 1593 1597 Step
1 10 B 290 300 293 297 Tread
1 10 B 312 326 317 322 Tread
1 10 B 336 350 340 345 Tread
1 10 B 361 372 365 369 Tread
1 10 B 384 398 389 394 Tread
1 10 B 409 420 412 417 Tread
1 10 B 432 446 435 442 Tread
1 10 B 457 469 460 467 Tread
1 10 B 480 492 485 489 Tread
1 1 B 1613 1625 1616 1622 Seam
1 4 B 397 408 399 406 Rear door
1 2 B 577 590 581 587 Pressed panel
1 4 B 422 434 423 429 Door inset
1 6 B 240 252 245 251 Door lip
1 2 B 602 612 605 611 Rear crease
1 5 B 1010 1020 1013 1017 Hinge
1 12 B 194 204 196 203 Pin
1 5 B 1032 1044 1035 1042 Hinge
1 12 B 218 230 220 226 Pin
1 1 B 1637 1648 1639 1647 Tail unit
1 21 B 0 12 4 10 Stop
1 13 B 241 254 243 249 Turn
1 22 B 1 12 5 11 Backup
1 23 B 1 14 3 11 Tail
1 21 B 24 36 27 35 Corner lens
1 21 B 49 62 53 57 Reflector
1 4 B 446 458 449 453 Rear door
1 2 B 626 638 628 634 Pressed panel
1 4 B 468 480 471 478 Door inset
1 6 B 266 278 267 275 Door lip
1 2 B 648 660 651 658 Rear crease
1 5 B 1056 1070 1061 1065 Hinge
1 12 B 241 252 245 251 Pin
1 5 B 1082 1092 1085 1091 Hinge
1 12 B 264 277 269 275 Pin
1 1 B 1662 1673 1663 1670 Tail unit
1 21 B 73 85 76 81 Stop
1 13 B 264 278 267 273 Turn
1 22 B 24 38 27 35 Backup
1 23 B 25 36 28 33 Tail
1 21 B 96 110 101 105 Corner lens
1 21 B 120 134 123 131 Reflector
1 14 B 530 540 533 538 Letter
1 14 B 554 565 557 562 Letter
1 14 B 578 588 579 587 Letter
1 14 B 601 614 605 609 Letter
1 14 B 626 636 628 634 Letter
1 14 B 648 662 653 658 Letter
1 14 B 674 686 676 681 Letter
1 14 B 698 710 699 706 Letter
1 14 B 722 734 724 731 Letter
1 15 B 50 60 52 57 Rear badge
1 2 B 674 685 677 681 Mark
1 2 B 697 708 700 705 Mark
1 2 B 720 733 724 730 Mark
1 1 B 1685 1697 1689 1693 Handle
1 10 B 506 517 509 514 Latch
1 5 B 1105 1116 1109 1115 Plate light
1 21 B 146 157 149 153 High stop
1 12 C 289 312 301 -1 Exhaust
1 1 C 1708 1732 1720 -1 Exhaust hollow
1 1 B 1758 1769 1761 1765 Plate frame
1 14 B 744 756 747 753 AX 0681
1 19 B 25 37 27 35 Band
1 20 B 25 38 27 33 Band
2 1 C 0 72 36 -1 Tire tread
2 1 C 145 216 181 -1 Shoulder
2 2 C 0 73 36 -1 Sidewall
2 1 C 289 360 325 -1 Bead
2 3 C 1 72 36 -1 Rim lip
2 4 C 0 73 36 -1 Dish
2 3 C 145 192 169 -1 Wheel face
2 1 C 432 456 445 -1 Vent
2 1 C 480 505 493 -1 Vent
2 1 C 528 552 541 -1 Vent
2 1 C 576 600 589 -1 Vent
2 1 C 625 648 636 -1 Vent
2 1 C 672 697 685 -1 Vent
2 1 C 720 745 732 -1 Vent
2 1 C 769 792 780 -1 Vent
2 1 C 816 840 828 -1 Vent
2 1 C 865 888 877 -1 Vent
2 4 C 145 192 169 -1 Hub ring
2 2 C 144 192 168 -1 Hub cap
2 5 C 1 25 12 -1 Bolt
2 5 C 49 73 60 -1 Bolt
2 5 C 97 121 109 -1 Bolt
2 5 C 145 169 157 -1 Bolt
2 5 C 192 217 205 -1 Bolt
2 3 C 241 265 253 -1 Center
3 1 C 1 72 36 -1 Tire tread
3 1 C 144 216 181 -1 Shoulder
3 2 C 1 72 37 -1 Sidewall
3 1 C 289 361 324 -1 Bead
3 3 C 1 72 36 -1 Rim lip
3 4 C 0 73 36 -1 Dish
3 3 C 145 192 169 -1 Wheel face
3 1 C 433 456 445 -1 Vent
3 1 C 481 504 493 -1 Vent
3 1 C 528 552 540 -1 Vent
3 1 C 577 601 588 -1 Vent
3 1 C 625 648 636 -1 Vent
3 1 C 672 697 685 -1 Vent
3 1 C 720 745 733 -1 Vent
3 1 C 769 792 780 -1 Vent
3 1 C 816 841 828 -1 Vent
3 1 C 864 888 876 -1 Vent
3 4 C 145 192 169 -1 Hub ring
3 2 C 145 193 168 -1 Hub cap
3 5 C 1 25 12 -1 Bolt
3 5 C 49 73 60 -1 Bolt
3 5 C 97 121 109 -1 Bolt
3 5 C 145 169 157 -1 Bolt
3 5 C 192 217 205 -1 Bolt
3 3 C 241 265 253 -1 Center
4 1 C 1 72 36 -1 Tire tread
4 1 C 144 216 180 -1 Shoulder
4 2 C 0 72 37 -1 Sidewall
4 1 C 289 361 325 -1 Bead
4 3 C 1 72 36 -1 Rim lip
4 4 C 1 72 37 -1 Dish
4 3 C 144 193 168 -1 Wheel face
4 1 C 432 456 444 -1 Vent
4 1 C 481 505 492 -1 Vent
4 1 C 528 552 540 -1 Vent
4 1 C 577 601 589 -1 Vent
4 1 C 624 649 636 -1 Vent
4 1 C 673 696 685 -1 Vent
4 1 C 721 744 732 -1 Vent
4 1 C 768 793 780 -1 Vent
4 1 C 817 840 829 -1 Vent
4 1 C 865 889 877 -1 Vent
4 4 C 145 193 168 -1 Hub ring
4 2 C 145 192 169 -1 Hub cap
4 5 C 1 25 12 -1 Bolt
4 5 C 49 73 60 -1 Bolt
4 5 C 97 121 109 -1 Bolt
4 5 C 145 169 157 -1 Bolt
4 5 C 192 217 205 -1 Bolt
4 3 C 240 265 252 -1 Center
5 1 C 0 73 37 -1 Tire tread
5 1 C 144 217 181 -1 Shoulder
5 2 C 1 73 37 -1 Sidewall
5 1 C 289 360 325 -1 Bead
5 3 C 1 72 36 -1 Rim lip
5 4 C 1 72 37 -1 Dish
5 3 C 144 193 168 -1 Wheel face
5 1 C 433 457 444 -1 Vent
5 1 C 480 505 492 -1 Vent
5 1 C 529 552 541 -1 Vent
5 1 C 576 601 588 -1 Vent
5 1 C 624 649 636 -1 Vent
5 1 C 673 696 685 -1 Vent
5 1 C 721 744 732 -1 Vent
5 1 C 769 792 781 -1 Vent
5 1 C 816 840 828 -1 Vent
5 1 C 864 889 877 -1 Vent
5 4 C 145 193 168 -1 Hub ring
5 2 C 145 193 168 -1 Hub cap
5 5 C 1 25 12 -1 Bolt
5 5 C 49 73 60 -1 Bolt
5 5 C 97 121 109 -1 Bolt
5 5 C 145 169 157 -1 Bolt
5 5 C 192 217 205 -1 Bolt
5 3 C 240 265 252 -1 Center
7 1 B 1 14 4 11 Frame
7 2 B 2 12 5 11 Pan
7 3 C 0 49 25 -1 Axle
7 1 C 25 96 61 -1 Wheel well
7 1 C 169 240 205 -1 Wheel well
7 3 C 97 145 120 -1 Axle
7 1 C 313 384 348 -1 Wheel well
7 1 C 456 529 493 -1 Wheel well
7 4 B 1 12 5 10 Skirt
7 2 B 24 37 29 33 Rocker
7 5 B 2 13 5 10 Rub strip
7 1 B 601 614 603 611 Lower lip
7 4 B 25 37 27 35 Skirt
7 2 B 48 61 51 59 Rocker
7 5 B 26 38 27 35 Rub strip
7 1 B 626 636 627 634 Lower lip
7 4 B 50 61 141 57 Skirt
7 2 B 73 86 77 82 Rocker
7 5 B 49 62 53 57 Rub strip
7 1 B 649 660 651 659 Lower lip
7 4 W 8 20 75 74 Arch shoulder
7 5 B 74 85 75 83 Fender lip
7 5 B 98 108 100 105 Fender lip
7 5 B 121 132 123 130 Fender lip
7 5 B 144 156 147 153 Fender lip
7 5 B 168 182 172 179 Fender lip
7 1 B 674 684 677 681 Splash guard
7 4 W 41 27 94 91 Arch shoulder
7 5 B 193 205 196 201 Fender lip
7 5 B 216 230 220 227 Fender lip
7 5 B 241 253 244 251 Fender lip
7 5 B 266 277 269 275 Fender lip
7 5 B 290 300 293 298 Fender lip
7 1 B 696 710 700 706 Splash guard
7 4 W 30 125 111 110 Arch shoulder
7 5 B 314 326 317 321 Fender lip
7 5 B 336 348 341 347 Fender lip
7 5 B 361 372 363 370 Fender lip
7 5 B 386 396 389 393 Fender lip
7 5 B 410 420 412 417 Fender lip
7 1 B 722 733 725 731 Splash guard
7 4 W 132 141 131 126 Arch shoulder
7 5 B 434 445 437 442 Fender lip
7 5 B 456 468 460 466 Fender lip
7 5 B 482 492 484 490 Fender lip
7 5 B 504 517 509 514 Fender lip
7 5 B 529 540 533 539 Fender lip
7 1 B 746 758 747 753 Splash guard
7 4 B 145 157 149 153 Cargo
7 4 B 168 182 173 179 Nose
7 4 B 192 206 197 201 Cab
7 4 W 223 231 221 173 Bonnet
7 4 W 241 249 237 234 Pillars
7 2 B 97 110 101 106 Roof gutter
7 6 B 2 13 5 11 Roof return
7 4 B 253 266 257 261 Roof
7 4 W 283 292 280 277 Roof bevel
7 2 B 122 133 125 129 Drain
7 6 B 25 36 28 35 Pressed rib
7 6 B 49 61 51 57 Pressed rib
7 6 B 72 84 75 82 Pressed rib
7 4 W 300 309 297 294 Roof bevel
7 2 B 146 157 148 153 Drain
7 6 B 98 108 99 105 Pressed rib
7 6 B 120 134 125 130 Pressed rib
7 6 B 144 156 148 155 Pressed rib
7 4 W 320 329 316 312 Roof cap
7 4 W 337 347 333 331 Roof cap
7 1 B 770 782 771 779 Front seal
7 7 B 1 12 5 11 Windscreen
7 8 B 2 14 5 9 Sun strip
7 5 B 553 565 556 563 Scuttle
7 4 B 348 362 351 357 Hood skin
7 6 B 170 180 171 177 Hood center
7 6 B 194 205 195 201 A pillar
7 2 B 168 181 171 178 Bonnet crease
7 1 B 794 804 795 802 Wiper
7 1 B 816 830 821 826 Wiper arm
7 1 B 840 853 844 849 Side rubber
7 1 W 872 880 868 866 Quarter rubber
7 7 B 24 36 27 35 Side glass
7 7 W 24 36 27 48 Quarter glass
7 9 B 1 13 5 9 Window trim
7 8 B 24 36 28 33 Division bar
7 10 B 1 12 5 9 Beltline
7 2 B 193 204 197 203 B pillar
7 1 B 882 895 885 893 Shut line
7 1 B 906 918 910 915 Door handle
7 10 B 26 36 28 33 Grip
7 1 B 932 944 933 939 Arm
7 2 B 217 228 220 227 Mirror case
7 2 B 240 252 244 249 Cap
7 5 B 577 588 581 587 Mirror tip
7 5 B 602 612 604 610 Mirror cap
7 11 B 1 14 3 11 Mirror
7 12 B 0 12 5 11 Convex
7 13 B 1 14 4 9 Repeater
7 1 B 954 966 959 965 Slider
7 2 B 266 277 269 273 Track
7 2 B 288 300 291 297 Recess
7 2 B 312 325 317 323 Rear seam
7 13 B 26 36 27 35 Side marker
7 13 B 48 62 51 58 Side marker
7 2 B 338 350 340 346 Lower channel
7 5 B 626 636 629 635 Step trim
7 1 B 980 990 983 989 Cab vent
7 10 B 48 61 51 58 Louvre
7 10 B 73 85 75 82 Louvre
7 10 B 97 109 101 105 Louvre
7 14 B 2 14 5 11 Cobalt
7 15 B 2 14 5 11 Yellow
7 16 B 1 14 5 10 Letter
7 16 B 26 36 28 33 Letter
7 16 B 48 62 53 58 Letter
7 16 B 72 85 75 83 Letter
7 16 B 98 108 100 106 Letter
7 16 B 122 132 123 130 Letter
7 16 B 144 156 147 155 Letter
7 16 B 170 181 173 177 Letter
7 16 B 194 206 196 201 Letter
7 6 B 216 229 220 225 A pillar
7 2 B 361 374 365 371 Bonnet crease
7 1 B 1002 1015 1007 1012 Wiper
7 1 B 1028 1039 1031 1037 Wiper arm
7 1 B 1050 1064 1055 1061 Side rubber
7 1 W 1082 1089 1079 1075 Quarter rubber
7 7 B 66 80 71 77 Side glass
7 7 W 66 80 71 90 Quarter glass
7 9 B 24 38 28 33 Window trim
7 8 B 50 60 51 57 Division bar
7 10 B 121 134 125 129 Beltline
7 2 B 385 397 387 393 B pillar
7 1 B 1093 1106 1096 1101 Shut line
7 1 B 1118 1128 1121 1125 Door handle
7 10 B 146 156 149 155 Grip
7 1 B 1140 1153 1144 1149 Arm
7 2 B 408 420 411 418 Mirror case
7 2 B 433 444 437 443 Cap
7 5 B 650 661 653 658 Mirror tip
7 5 B 672 685 675 682 Mirror cap
7 11 B 25 36 28 33 Mirror
7 12 B 24 38 29 35 Convex
7 13 B 72 84 76 82 Repeater
7 1 B 1166 1178 1167 1174 Slider
7 2 B 458 468 460 465 Track
7 2 B 482 494 485 491 Recess
7 2 B 506 516 508 513 Rear seam
7 13 B 96 108 100 107 Side marker
7 13 B 120 134 123 130 Side marker
7 2 B 529 542 531 538 Lower channel
7 5 B 697 708 699 705 Step trim
7 1 B 1188 1200 1192 1197 Cab vent
7 10 B 169 181 172 178 Louvre
7 10 B 194 206 197 203 Louvre
7 10 B 216 228 219 227 Louvre
7 14 B 24 37 29 35 Cobalt
7 15 B 24 37 29 35 Yellow
7 16 B 216 230 221 227 Letter
7 16 B 241 254 243 251 Letter
7 16 B 264 276 267 274 Letter
7 16 B 288 301 292 297 Letter
7 16 B 314 326 315 322 Letter
7 16 B 336 349 341 347 Letter
7 16 B 361 372 364 369 Letter
7 16 B 386 397 389 395 Letter
7 16 B 409 420 411 417 Letter
7 4 B 374 384 377 381 Front panel
7 1 B 1212 1225 1215 1222 Upper grille
7 12 B 50 61 51 59 Grille slat
7 12 B 72 84 75 83 Grille slat
7 12 B 98 110 99 106 Grille slat
7 12 B 120 133 124 130 Grille slat
7 17 B 1 12 5 11 Grille header
7 17 B 26 38 27 33 Badge trim
7 18 B 1 14 5 11 Badge
7 16 B 433 445 437 441 Badge mark
7 16 B 456 469 460 465 Badge mark
7 16 B 482 494 485 490 Badge mark
7 5 B 722 734 725 730 Front bumper
7 19 B 1 14 5 11 Impact strip
7 1 B 1238 1250 1239 1246 Intake
7 1 B 1260 1272 1264 1269 Front splitter
7 5 B 746 756 749 753 Intake fin
7 5 B 768 781 771 778 Intake fin
7 5 B 794 804 797 802 Intake fin
7 1 B 1284 1298 1289 1294 Light frame
7 12 B 144 156 149 153 Reflector
7 9 B 49 60 51 59 Upper lens
7 20 B 2 14 5 9 Running light
7 20 B 24 38 27 34 Projector
7 13 B 145 158 147 154 Indicator
7 10 B 242 254 245 250 Wrap
7 13 B 169 180 171 179 Wrap indicator
7 5 B 818 829 820 825 Bumper end
7 5 W 847 855 843 840 Front corner
7 1 B 1310 1320 1311 1317 Fog socket
7 20 C 49 96 73 -1 Fog light
7 1 B 1333 1346 1337 1343 Light frame
7 12 B 169 180 171 178 Reflector
7 9 B 74 85 77 82 Upper lens
7 20 B 145 158 147 154 Running light
7 20 B 170 180 173 177 Projector
7 13 B 192 204 197 203 Indicator
7 10 B 264 278 269 274 Wrap
7 13 B 216 228 219 226 Wrap indicator
7 5 B 858 872 861 867 Bumper end
7 5 W 888 897 885 884 Front corner
7 1 B 1356 1368 1361 1367 Fog socket
7 20 C 193 240 217 -1 Fog light
7 1 B 1381 1392 1383 1391 Plate frame
7 16 B 505 516 507 515 AX 0681
7 14 B 48 61 51 57 Band
7 15 B 48 61 52 57 Band
7 2 B 553 565 557 563 Rear sill
7 5 B 900 912 905 909 Rear bumper
7 5 B 926 938 929 935 Rear bumper return
7 5 W 955 965 953 949 Rear corner
7 5 B 966 978 971 977 Rear bumper return
7 5 W 997 1005 995 991 Rear corner
7 1 B 1589 1602 1593 1597 Step
7 10 B 290 300 293 297 Tread
7 10 B 312 326 317 322 Tread
7 10 B 336 350 340 345 Tread
7 10 B 361 372 365 369 Tread
7 10 B 384 398 389 394 Tread
7 10 B 409 420 412 417 Tread
7 10 B 432 446 435 442 Tread
7 10 B 457 469 460 467 Tread
7 10 B 480 492 485 489 Tread
7 1 B 1613 1625 1616 1622 Seam
7 4 B 397 408 399 406 Rear door
7 2 B 577 590 581 587 Pressed panel
7 4 B 422 434 423 429 Door inset
7 6 B 240 252 245 251 Door lip
7 2 B 602 612 605 611 Rear crease
7 5 B 1010 1020 1013 1017 Hinge
7 12 B 194 204 196 203 Pin
7 5 B 1032 1044 1035 1042 Hinge
7 12 B 218 230 220 226 Pin
7 1 B 1637 1648 1639 1647 Tail unit
7 21 B 0 12 4 10 Stop
7 13 B 241 254 243 249 Turn
7 22 B 1 12 5 11 Backup
7 23 B 1 14 3 11 Tail
7 21 B 24 36 27 35 Corner lens
7 21 B 49 62 53 57 Reflector
7 14 B 72 84 75 83 Blue
7 15 B 72 84 75 83 Yellow
7 4 B 446 458 449 453 Rear door
7 2 B 626 638 628 634 Pressed panel
7 4 B 468 480 471 478 Door inset
7 6 B 266 278 267 275 Door lip
7 2 B 648 660 651 658 Rear crease
7 5 B 1056 1070 1061 1065 Hinge
7 12 B 241 252 245 251 Pin
7 5 B 1082 1092 1085 1091 Hinge
7 12 B 264 277 269 275 Pin
7 1 B 1662 1673 1663 1670 Tail unit
7 21 B 73 85 76 81 Stop
7 13 B 264 278 267 273 Turn
7 22 B 24 38 27 35 Backup
7 23 B 25 36 28 33 Tail
7 21 B 96 110 101 105 Corner lens
7 21 B 120 134 123 131 Reflector
7 14 B 98 110 101 106 Blue
7 15 B 98 110 101 106 Yellow
7 16 B 530 540 533 538 Letter
7 16 B 554 565 557 562 Letter
7 16 B 578 588 579 587 Letter
7 16 B 601 614 605 609 Letter
7 16 B 626 636 628 634 Letter
7 16 B 648 662 653 658 Letter
7 16 B 674 686 676 681 Letter
7 16 B 698 708 699 706 Letter
7 16 B 722 734 724 731 Letter
7 17 B 50 60 52 57 Rear badge
7 2 B 674 685 677 681 Mark
7 2 B 697 708 700 705 Mark
7 2 B 720 733 724 730 Mark
7 1 B 1685 1697 1689 1693 Handle
7 10 B 506 517 509 514 Latch
7 5 B 1105 1116 1109 1115 Plate light
7 21 B 146 157 149 153 High stop
7 12 C 289 312 301 -1 Exhaust
7 1 C 1708 1732 1720 -1 Exhaust hollow
7 1 B 1758 1769 1761 1765 Plate frame
7 16 B 744 756 747 753 AX 0681
7 14 B 121 134 123 131 Band
7 15 B 121 134 124 131 Band
8 1 C 0 72 36 -1 Tire tread
8 1 C 145 216 181 -1 Shoulder
8 2 C 0 73 36 -1 Sidewall
8 1 C 289 360 325 -1 Bead
8 3 C 1 72 36 -1 Rim lip
8 4 C 0 73 36 -1 Dish
8 3 C 145 192 169 -1 Wheel face
8 1 C 432 456 445 -1 Vent
8 1 C 480 505 493 -1 Vent
8 1 C 528 552 541 -1 Vent
8 1 C 576 600 589 -1 Vent
8 1 C 625 648 636 -1 Vent
8 1 C 672 697 685 -1 Vent
8 1 C 720 745 732 -1 Vent
8 1 C 769 792 780 -1 Vent
8 1 C 816 840 828 -1 Vent
8 1 C 865 888 877 -1 Vent
8 4 C 145 192 169 -1 Hub ring
8 2 C 144 192 168 -1 Hub cap
8 5 C 1 25 12 -1 Bolt
8 5 C 49 73 60 -1 Bolt
8 5 C 97 121 109 -1 Bolt
8 5 C 145 169 157 -1 Bolt
8 5 C 192 217 205 -1 Bolt
8 3 C 241 265 253 -1 Center
9 1 C 1 72 36 -1 Tire tread
9 1 C 144 216 181 -1 Shoulder
9 2 C 1 72 37 -1 Sidewall
9 1 C 289 361 324 -1 Bead
9 3 C 1 72 36 -1 Rim lip
9 4 C 0 73 36 -1 Dish
9 3 C 145 192 169 -1 Wheel face
9 1 C 433 456 445 -1 Vent
9 1 C 481 504 493 -1 Vent
9 1 C 528 552 540 -1 Vent
9 1 C 577 601 588 -1 Vent
9 1 C 625 648 636 -1 Vent
9 1 C 672 697 685 -1 Vent
9 1 C 720 745 733 -1 Vent
9 1 C 769 792 780 -1 Vent
9 1 C 816 841 828 -1 Vent
9 1 C 864 888 876 -1 Vent
9 4 C 145 192 169 -1 Hub ring
9 2 C 145 193 168 -1 Hub cap
9 5 C 1 25 12 -1 Bolt
9 5 C 49 73 60 -1 Bolt
9 5 C 97 121 109 -1 Bolt
9 5 C 145 169 157 -1 Bolt
9 5 C 192 217 205 -1 Bolt
9 3 C 241 265 253 -1 Center
10 1 C 1 72 36 -1 Tire tread
10 1 C 144 216 180 -1 Shoulder
10 2 C 0 72 37 -1 Sidewall
10 1 C 289 361 325 -1 Bead
10 3 C 1 72 36 -1 Rim lip
10 4 C 1 72 37 -1 Dish
10 3 C 144 193 168 -1 Wheel face
10 1 C 432 456 444 -1 Vent
10 1 C 481 505 492 -1 Vent
10 1 C 528 552 540 -1 Vent
10 1 C 577 601 589 -1 Vent
10 1 C 624 649 636 -1 Vent
10 1 C 673 696 685 -1 Vent
10 1 C 721 744 732 -1 Vent
10 1 C 768 793 780 -1 Vent
10 1 C 817 840 829 -1 Vent
10 1 C 865 889 877 -1 Vent
10 4 C 145 193 168 -1 Hub ring
10 2 C 145 192 169 -1 Hub cap
10 5 C 1 25 12 -1 Bolt
10 5 C 49 73 60 -1 Bolt
10 5 C 97 121 109 -1 Bolt
10 5 C 145 169 157 -1 Bolt
10 5 C 192 217 205 -1 Bolt
10 3 C 240 265 252 -1 Center
11 1 C 0 73 37 -1 Tire tread
11 1 C 144 217 181 -1 Shoulder
11 2 C 1 73 37 -1 Sidewall
11 1 C 289 360 325 -1 Bead
11 3 C 1 72 36 -1 Rim lip
11 4 C 1 72 37 -1 Dish
11 3 C 144 193 168 -1 Wheel face
11 1 C 433 457 444 -1 Vent
11 1 C 480 505 492 -1 Vent
11 1 C 529 552 541 -1 Vent
11 1 C 576 601 588 -1 Vent
11 1 C 624 649 636 -1 Vent
11 1 C 673 696 685 -1 Vent
11 1 C 721 744 732 -1 Vent
11 1 C 769 792 781 -1 Vent
11 1 C 816 840 828 -1 Vent
11 1 C 864 889 877 -1 Vent
11 4 C 145 193 168 -1 Hub ring
11 2 C 145 193 168 -1 Hub cap
11 5 C 1 25 12 -1 Bolt
11 5 C 49 73 60 -1 Bolt
11 5 C 97 121 109 -1 Bolt
11 5 C 145 169 157 -1 Bolt
11 5 C 192 217 205 -1 Bolt
11 3 C 240 265 252 -1 Center
]==]

local function u32(bytes,i)
    local a,b,c,d=string.byte(bytes,i,i+3)
    return a+256*(b+256*(c+256*d))
end
local function f32(bytes,i)
    local n=u32(bytes,i)
    local exponent=math.floor(n/8388608)%256
    assert(exponent<255,"GLB / non-finite value")
    local fraction=n%8388608
    local x=exponent==0 and fraction*2^(-149) or (1+fraction/8388608)*2^(exponent-127)
    return n>=2147483648 and -x or x
end
local function toStuds(x,y,z)
    return V(-x,y,-z)/.395
end
local function decode(bytes)
    local jsonLength=u32(bytes,13)
    local bin=29+jsonLength
    assert(u32(bytes,9)==#bytes and jsonLength==51868 and u32(bytes,bin-8)==#bytes-bin+1,"GLB / size")
    local doc=game:GetService("HttpService"):JSONDecode(bytes:sub(21,20+jsonLength))
    assert(doc.asset.version=="2.0" and #doc.nodes==12 and #doc.meshes==10,"GLB / layout")
    local palette={}
    for i,mat in ipairs(doc.materials) do
        local group,r,g,b=mat.name:match("^(%a+)(%d+) (%d+) (%d+)$")
        assert(group,"GLB / material")
        palette[i]={color=rgb(tonumber(r),tonumber(g),tonumber(b)),material=group=="Metal" and metal or smooth}
    end
    local nodes={}
    for i,node in ipairs(doc.nodes) do
        if node.mesh then
            local mesh=doc.meshes[node.mesh+1]
            local offset=node.translation or {0,0,0}
            local item={pos=toStuds(offset[1],offset[2],offset[3]),parts={},sources={}}
            nodes[i]=item
            for j,prim in ipairs(mesh.primitives) do
                local acc=doc.accessors[prim.attributes.POSITION+1]
                local view=doc.bufferViews[acc.bufferView+1]
                assert(acc.componentType==5126 and acc.type=="VEC3" and view.buffer==0,"GLB / positions")
                local first=bin+(acc.byteOffset or 0)+(view.byteOffset or 0)
                local stride=view.byteStride or 12
                assert(first>=bin and stride>=12 and first+stride*(acc.count-1)+11<=#bytes,"GLB / bounds")
                item.sources[j]={offset=first,step=stride,n=acc.count,paint=palette[prim.material+1]}
            end
        end
    end
    local function vertex(src,idx)
        local k=tonumber(idx)
        assert(k>=0 and k<src.n,"GLB / vertex index")
        local p=src.offset+src.step*k
        return toStuds(f32(bytes,p),f32(bytes,p+4),f32(bytes,p+8))
    end
    local count=0
    for line in map:gmatch("[^\r\n]+") do
        local node,prim,shape,i,j,k,l,name=line:match("^(%d+) (%d+) (%a) (%d+) (%d+) (%d+) (%-?%d+) (.+)$")
        local section=nodes[tonumber(node)]
        local src=section.sources[tonumber(prim)]
        local a,b,c=vertex(src,i),vertex(src,j),vertex(src,k)
        local dx,dy=b-a,c-a
        local pos,depth
        if shape=="C" then
            pos=(b+c)*.5
            dy=-dy
            depth=dy.Magnitude
        else
            local dz=vertex(src,l)-a
            pos=a+(dx+dy+dz)*.5
            depth=dz.Magnitude
        end
        local x=dx.Unit
        local z=x:Cross(dy).Unit
        local y=z:Cross(x).Unit
        local size=V(dx.Magnitude,dy.Magnitude,depth)
        assert(math.min(size.X,size.Y,size.Z)>.001 and size.Magnitude<25 and pos.Magnitude<15,"GLB / part")
        local part={name=name,pos=pos,size=size,rot=CFrame.fromMatrix(ZERO,x,y,z),shape=shape,paint=src.paint}
        section.parts[#section.parts+1]=part
        if name=="Tire tread" then section.radius=size.Y*.5 end
        count=count+1
    end
    assert(count==770 and #nodes[1].parts==281 and #nodes[7].parts==289,"GLB / incomplete")
    for _,i in ipairs({2,3,4,5,8,9,10,11}) do
        assert(nodes[i].radius and #nodes[i].parts==25,"GLB / wheel")
    end
    return nodes
end

local geometry
local lamps={
    ["Running light"]={"drl",nil,ink},Projector={"head",nil,chrome},["Fog light"]={"fog",nil,chrome},
    Stop={"stop",rgb(255,43,32)},["High stop"]={"stop",rgb(255,50,36)},
    Tail={"tail",nil,red},Backup={"reverse",ink}
}
local function buildGLB(container,striped,scale,preview)
    local start=striped and 7 or 1
    local rig={root=container,wheels={},lamps={},scale=scale,radius=geometry[start+1].radius}
    local labels={"Panel van","FrontL","FrontR","RearL","RearR"}
    for i,label in ipairs(labels) do
        local node=geometry[start+i-1]
        local model=make("Model",container,{Name=label})
        for _,def in ipairs(node.parts) do
            local p=Instance.new(def.shape=="W" and "WedgePart" or "Part")
            local name=def.name
            p.Name=name
            if def.shape=="C" then p.Shape=Enum.PartType.Cylinder end
            p.Anchored=true
            p.CanCollide=false
            p.CanTouch=false
            p.CanQuery=false
            p.CastShadow=not preview and math.min(def.size.X,def.size.Y,def.size.Z)>.065
            p.Size=def.size*scale
            p.CFrame=CF(def.pos*scale)*def.rot
            p.Material=def.paint.material
            p.Color=def.paint.color
            p.TopSurface=Enum.SurfaceType.Smooth
            p.BottomSurface=Enum.SurfaceType.Smooth
            if name=="Windscreen" or name=="Side glass" or name=="Quarter glass" then p.Reflectance=.16
            elseif name=="Cargo" or name=="Bonnet" or name=="Roof" then p.Reflectance=.055 end
            p.Parent=model
            local lamp=lamps[name]
            if lamp then
                local light
                if name=="Projector" and not preview then
                    light=make("SpotLight",p,{Name="Dipped beam",Enabled=false,Brightness=2.2,Range=42*scale,
                        Angle=68,Color=bulb,Face=Enum.NormalId.Front,Shadows=false})
                end
                table.insert(rig.lamps,{p=p,mode=lamp[1],on=lamp[2] or p.Color,off=lamp[3] or p.Color,light=light})
            elseif name=="AX 0681" and not preview then
                local surface=make("SurfaceGui",p,{Name="Registration",
                    Face=def.pos.Z<0 and Enum.NormalId.Front or Enum.NormalId.Back,
                    CanvasSize=Vector2.new(360,80),LightInfluence=.25,MaxDistance=75})
                make("TextLabel",surface,{BackgroundTransparency=1,Font=Enum.Font.GothamBold,
                    Size=UDim2.fromScale(.88,.9),Position=UDim2.fromScale(.1,.05),
                    Text=name,TextColor3=black,TextScaled=true})
            end
        end
        model.WorldPivot=CFrame.identity
        if i==1 then rig.body=model else
            local at=CF(node.pos*scale)
            model:PivotTo(at)
            table.insert(rig.wheels,{model=model,at=at,steer=i<=3})
        end
    end
    return rig
end

local sides = {-1,1}
local axles = {-3.96,3.78}
local radius, track = 0.94, 2.075
local rubber, dark, black = rgb(31,32,36), rgb(39,44,51), rgb(12,15,20)
local steel, rim, chrome = rgb(77,84,93), rgb(152,161,171), rgb(199,211,217)
local glass, tint, sky = rgb(35,53,70), rgb(22,33,46), rgb(69,92,111)
local ink, blue, gold = rgb(241,244,249), rgb(30,82,218), rgb(255,215,42)
local red, amber, bulb = rgb(163,24,30), rgb(255,149,35), rgb(255,246,218)

-- Кузов и четыре колеса имеют независимые точки вращения.
local function buildOffline(container, striped, scale, preview)
    local paint = striped and rgb(38,59,48) or rgb(24,27,34)
    local highlight = striped and rgb(57,78,64) or rgb(45,50,59)
    local shade = striped and rgb(29,45,38) or rgb(18,21,28)
    local rig = {root=container, wheels={}, lamps={}, scale=scale}
    local body = make("Model",container,{Name="Panel van"})
    rig.body = body
    local parent = body
    local function part(name, color, x,y,z, w,h,d, rot, mat, kind)
        local p=Instance.new(kind=="wedge" and "WedgePart" or "Part")
        p.Name=name
        if kind=="round" then p.Shape=Enum.PartType.Cylinder end
        p.Anchored=true
        p.CanCollide=false
        p.CanTouch=false
        p.CanQuery=false
        p.CastShadow=not preview and math.min(w,h,d)>.065
        p.Size=V(w,h,d)*scale
        p.CFrame=CF(x*scale,y*scale,z*scale)*(rot or CFrame.identity)
        p.Material=mat or smooth
        p.Color=color
        p.TopSurface=Enum.SurfaceType.Smooth
        p.BottomSurface=Enum.SurfaceType.Smooth
        if color==glass or color==tint then p.Reflectance=.16
        elseif color==paint then p.Reflectance=.055 end
        p.Parent=parent
        return p
    end
    local function round(name,c,x,y,z,w,diam,mat,rot)
        return part(name,c,x,y,z,w,diam,diam,rot,mat,"round")
    end
    -- Профиль в плоскости YZ. Высокий торец стандартного клина на +Z.
    local function line(name,c,x,y1,z1,y2,z2,width,thick,mat)
        local dy,dz=y2-y1,z2-z1
        return part(name,c,x,(y1+y2)/2,(z1+z2)/2,width,thick,
            math.sqrt(dy*dy+dz*dz),A(-math.atan2(dy,dz),0,0),mat)
    end
    local function lamp(p,mode,lit,beam)
        local light
        if beam and not preview then
            light=make("SpotLight",p,{Name="Dipped beam",Enabled=false,
                Brightness=2.2,Range=42*scale,Angle=68,Color=bulb,
                Face=Enum.NormalId.Front,Shadows=false})
        end
        table.insert(rig.lamps,{p=p,mode=mode,on=lit,off=p.Color,light=light})
    end
    local function plate(z,front)
        local sign=front and -1 or 1
        local y=front and 1.245 or 1.72
        part("Plate frame",black,0,y,z,1.39,.375,.067)
        local tile=part("AX 0681",ink,0,y,z+sign*.044,1.29,.29,.03)
        part("Band",blue,-sign*.581,y,z+sign*.063,.116,.281,.018)
        part("Band",gold,-sign*.581,y-.06,z+sign*.075,.081,.07,.012)
        if not preview then
            local surface=make("SurfaceGui",tile,{Name="Registration",
                Face=front and Enum.NormalId.Front or Enum.NormalId.Back,
                CanvasSize=Vector2.new(360,80),LightInfluence=.25,MaxDistance=75})
            make("TextLabel",surface,{BackgroundTransparency=1,Font=Enum.Font.GothamBold,
                Size=UDim2.fromScale(.88,.9),Position=UDim2.fromScale(.1,.05),
                Text="AX 0681",TextColor3=black,TextScaled=true})
        end
    end

    -- Надпись выполнена объёмными штрихами. На левом борту порядок
    -- штрихов разворачивается, поэтому буквы не зеркальные.
    local function lettering(s,rear,start,base,k)
        local function stroke(u,v,a,b,t,offset)
            offset=offset or 0
            local du,dv=a-u,b-v
            local mid=start+(a+u)*.5*k
            local y=base+(b+v)*.5*k
            local len=math.sqrt(du*du+dv*dv)*k
            if rear then
                part("Letter",ink,mid,y,6.119+offset,len,t*k,.024,A(0,0,math.atan2(dv,du)))
            else
                line("Letter",ink,s*(2.445+offset),base+v*k,start-s*u*k,base+b*k,start-s*a*k,.033,t*k)
            end
        end
        stroke(0,2.74,2.32,2.74,.52)
        stroke(1.16,0,1.16,2.50,.59,.003)
        stroke(2.84,.01,2.84,3,.52,.003)
        stroke(3.1,.26,4.84,.26,.52)
        stroke(4.54,.5,4.54,3,.52,.003)
        stroke(4.61,-.3,4.61,.01,.46,.003)
        stroke(5.36,0,5.36,3,.54)
        stroke(5.47,1.03,7.27,2.82,.54,.009)
        stroke(6.11,1.62,7.36,.15,.55,.004)
    end

    -- Порог, рама и настоящие вырезы арок.
    part("Frame",black,0,1.25,0,3.37,1.23,11.44)
    part("Pan",shade,0,1.875,0,4.35,.27,11.6)
    for _,z in ipairs(axles) do
        round("Axle",dark,0,.98,z,3.92,.26,metal)
        for _,s in ipairs(sides) do
            round("Wheel well",black,1.75*s,1.10,z,.12,2.025)
        end
    end
    for _,span in ipairs({{-5.77,-5.07},{-2.85,2.67},{4.89,5.96}}) do
        local z,d=(span[1]+span[2])*.5,span[2]-span[1]
        part("Skirt",paint,0,1.41,z,4.76,1.20,d)
        part("Rocker",shade,0,.815,z,4.66,.214,d)
        part("Rub strip",dark,0,1.52,z,4.807,.243,d)
        part("Lower lip",black,0,.744,z,4.73,.095,d)
    end
    for _,z in ipairs(axles) do
        for _,s in ipairs(sides) do
            part("Arch shoulder",paint,0,1.708,z+s*.787,4.76,.604,.646,
                A(0,s==1 and 0 or pi,pi),nil,"wedge")
            local x=s*2.391
            local contour={{-1.11,.84},{-1.11,1.395},{-.464,2.01},
                {.464,2.01},{1.11,1.395},{1.11,.84}}
            for i=1,#contour-1 do
                local a,b=contour[i],contour[i+1]
                line("Fender lip",dark,x,a[2],z+a[1],b[2],z+b[1],.104,.092)
            end
            part("Splash guard",black,s*2.06,.68,z+1.14,.61,.60,.075)
        end
    end

    -- Грузовой отсек, скат лобового стекла и многослойная крыша.
    part("Cargo",paint,0,3.465,1.69,4.81,2.91,8.52)
    part("Nose",paint,0,2.41,-4.17,4.78,.80,3.2)
    part("Cab",paint,0,3.205,-3.38,4.8,.79,1.62)
    part("Bonnet",paint,0,3.205,-4.98,4.78,.79,1.58,nil,nil,"wedge")
    part("Pillars",paint,0,4.26,-3.38,4.76,1.32,1.62,nil,nil,"wedge")
    part("Roof gutter",shade,0,4.927,1.69,4.89,.086,8.57)
    part("Roof return",highlight,0,4.98,1.69,4.76,.075,8.47)
    part("Roof",paint,0,5.065,1.69,4.51,.125,8.29)
    for _,s in ipairs(sides) do
        part("Roof bevel",paint,s*2.301,5.054,1.69,8.30,.148,.209,A(0,-s*pi/2,0),nil,"wedge")
        part("Drain",shade,2.12*s,5.134,1.69,.048,.045,8.03)
        for j=1,3 do
            part("Pressed rib",highlight,s*(j-.5)*.62,5.136,1.95,.104,.041,6.74)
        end
    end
    for _,s in ipairs(sides) do
        part("Roof cap",paint,0,5.054,1.69+s*4.211,4.5,.148,.14,A(0,s==1 and pi or 0,0),nil,"wedge")
    end

    line("Front seal",black,0,3.586,-4.236,4.923,-2.588,4.49,.067)
    line("Windscreen",glass,0,3.643,-4.192,4.874,-2.676,4.26,.084)
    line("Sun strip",tint,0,4.72,-2.90,4.873,-2.712,4.29,.055)
    line("Scuttle",dark,0,3.587,-4.313,3.697,-4.181,4.63,.068)
    line("Hood skin",paint,0,2.83,-5.78,3.58,-4.275,4.48,.058)
    line("Hood center",highlight,0,2.889,-5.68,3.537,-4.387,2.87,.057)
    for _,s in ipairs(sides) do
        line("A pillar",highlight,s*2.30,3.598,-4.225,4.95,-2.577,.14,.103)
        line("Bonnet crease",shade,s*1.63,2.86,-5.725,3.578,-4.284,.052,.084)
        part("Wiper",black,s*.99,3.761,-4.124,1.84,.045,.055,A(0,.086,.07))
        part("Wiper arm",black,s*.99+.28,3.704,-4.19,.85,.042,.038,A(0,.175,.15))

        -- Дверь водителя, боковое стекло, направляющая и зеркало.
        part("Side rubber",black,s*2.419,4.112,-1.932,.047,1.404,1.367)
        part("Quarter rubber",black,s*2.419,4.112,-3.472,.047,1.404,1.714,nil,nil,"wedge")
        part("Side glass",glass,s*2.452,4.119,-1.949,.03,1.203,1.203)
        part("Quarter glass",glass,s*2.452,4.119,-3.288,.03,1.203,1.475,nil,nil,"wedge")
        line("Window trim",sky,s*2.476,3.525,-3.89,4.677,-2.49,.025,.038)
        part("Division bar",tint,s*2.48,3.932,-2.95,.026,.851,.061)
        part("Beltline",steel,s*2.462,3.431,-2.773,.027,.043,2.944)
        part("B pillar",shade,s*2.431,3.817,-1.234,.051,2.146,.117)
        part("Shut line",black,s*2.408,2.1,-1.272,.032,2.404,.031)
        part("Door handle",black,s*2.461,3.115,-1.734,.086,.17,.536)
        part("Grip",steel,s*2.526,3.122,-1.734,.065,.067,.398)
        part("Arm",black,s*2.641,3.57,-3.728,.484,.107,.177,A(0,s*.23,0))
        part("Mirror case",shade,s*2.933,3.807,-3.76,.552,.733,.292)
        part("Cap",shade,s*2.933,3.817,-3.761,.48,.813,.235)
        part("Mirror tip",dark,s*3.202,3.815,-3.76,.059,.632,.204)
        part("Mirror cap",dark,s*2.936,3.845,-3.908,.492,.64,.097)
        part("Mirror",sky,s*2.935,3.865,-3.60,.457,.568,.035,nil,metal)
        part("Convex",steel,s*2.935,3.501,-3.60,.455,.104,.041,nil,metal)
        part("Repeater",amber,s*3.188,3.597,-3.81,.046,.069,.271)
        part("Slider",black,s*2.412,3.46,1.83,.026,2.848,.027)
        part("Track",shade,s*2.416,3.031,3.837,.029,.10,3.935)
        part("Recess",shade,s*2.415,4.824,2.29,.027,.041,6.85)
        part("Rear seam",shade,s*2.421,3.444,5.803,.037,2.821,.046)
        part("Side marker",amber,s*2.421,1.521,5.342,.04,.113,.306)
        part("Side marker",amber,s*2.421,1.521,-2.435,.04,.113,.306)
        part("Lower channel",shade,s*2.383,1.092,-.088,.023,.049,5.255)
        part("Step trim",dark,s*2.367,.743,-1.961,.167,.099,1.616)
        part("Cab vent",black,s*2.414,3.022,-3.894,.035,.194,.441)
        for j=-1,1 do
            part("Louvre",steel,s*2.435,3.022,-3.894+.099*j,.025,.135,.033,A(.31,0,0))
        end
        if striped then
            part("Cobalt",blue,s*2.424,2.56,.082,.035,.311,11.692)
            part("Yellow",gold,s*2.424,2.252,.082,.035,.305,11.692)
            lettering(s,false,3.32+s*2.31,2.961,.612)
        else
            lettering(s,false,2.213+s*3.268,2.141,.873)
        end
    end

    -- Решётка радиатора, оптика с отражателями, бампер.
    part("Front panel",paint,0,2.02,-5.804,4.46,1.581,.16)
    part("Upper grille",black,0,2.393,-5.915,2.862,.816,.109)
    for i=0,3 do
        part("Grille slat",steel,0,2.094+i*.19,-5.98,2.758,.052,.058,nil,metal)
    end
    part("Grille header",chrome,0,2.809,-5.972,2.926,.072,.062,nil,metal)
    part("Badge trim",chrome,0,2.426,-6.022,.76,.322,.059,nil,metal)
    part("Badge",rgb(29,62,113),0,2.427,-6.062,.686,.251,.051)
    for j=-1,1 do
        part("Badge mark",ink,j*.13,2.425,-6.094,.069,.16,.017,A(0,0,-.452))
    end
    part("Front bumper",dark,0,1.379,-5.883,4.584,1.064,.362)
    part("Impact strip",rubber,0,1.744,-6.058,4.65,.21,.177)
    part("Intake",black,0,1.234,-6.074,3.248,.569,.085)
    part("Front splitter",black,0,.891,-5.913,4.513,.121,.442)
    for i=-1,1 do
        part("Intake fin",dark,0,1.248+i*.128,-6.129,3.20,.043,.039)
    end
    for _,s in ipairs(sides) do
        part("Light frame",black,1.865*s,2.38,-5.869,.971,.947,.215)
        part("Reflector",steel,1.88*s,2.389,-5.984,.835,.802,.066,nil,metal)
        part("Upper lens",sky,1.877*s,2.603,-6.029,.772,.255,.035)
        lamp(part("Running light",ink,1.871*s,2.701,-6.064,.715,.073,.042),"drl",bulb)
        lamp(part("Projector",chrome,1.765*s,2.294,-6.037,.518,.324,.076),
            "head",bulb,true)
        part("Indicator",amber,2.166*s,2.299,-6.04,.201,.341,.073)
        part("Wrap",steel,2.36*s,2.431,-5.67,.132,.737,.471)
        part("Wrap indicator",amber,2.433*s,2.284,-5.778,.053,.181,.221)
        part("Bumper end",dark,2.269*s,1.366,-5.548,.296,.994,.738)
        part("Front corner",dark,s*2.354,1.366,-5.99,.994,.127,.146,A(0,0,-s*pi/2),nil,"wedge")
        part("Fog socket",black,2.006*s,1.285,-6.077,.587,.461,.076)
        lamp(round("Fog light",chrome,2.002*s,1.285,-6.132,.053,.26,metal,A(0,pi/2,0)),"fog",bulb)
    end
    plate(-6.191,true)

    -- Корма видна большую часть времени. Раздельные двери, фонари и подножка.
    part("Rear sill",shade,0,1.1,5.986,4.592,.746,.199)
    part("Rear bumper",dark,0,.973,6.033,4.544,.594,.404)
    for _,s in ipairs(sides) do
        part("Rear bumper return",dark,2.35*s,.968,5.75,.194,.584,.656)
        part("Rear corner",dark,s*2.358,.973,6.155,.594,.176,.16,A(0,pi,s*pi/2),nil,"wedge")
    end
    part("Step",black,0,1.199,6.24,3.32,.128,.306)
    for j=-4,4 do part("Tread",steel,j*.347,1.267,6.254,.202,.022,.216) end
    part("Seam",black,0,3.09,6.006,4.165,3.657,.079)
    for _,s in ipairs(sides) do
        local x=1.032*s
        part("Rear door",paint,x,3.085,6.049,2.015,3.603,.079)
        part("Pressed panel",shade,x,3.786,6.09,1.802,1.793,.019)
        part("Door inset",paint,x,3.788,6.103,1.681,1.665,.017)
        part("Door lip",highlight,x,2.804,6.094,1.91,.042,.036)
        part("Rear crease",shade,x,1.427,6.096,1.933,.065,.028)
        for _,y in ipairs({1.853,4.419}) do
            part("Hinge",dark,2.083*s,y,6.116,.372,.128,.096)
            part("Pin",steel,2.156*s,y,6.173,.086,.187,.055,nil,metal)
        end
        part("Tail unit",black,2.238*s,3.19,6.028,.324,1.952,.164)
        lamp(part("Stop",red,2.237*s,3.802,6.121,.269,.609,.048),"stop",rgb(255,43,32))
        part("Turn",amber,2.237*s,3.326,6.122,.269,.25,.049)
        lamp(part("Backup",chrome,2.237*s,3.04,6.122,.269,.229,.05),"reverse",ink)
        lamp(part("Tail",red,2.237*s,2.568,6.123,.269,.605,.05),"tail",rgb(248,34,32))
        part("Corner lens",red,2.407*s,3.18,5.949,.039,1.749,.18)
        part("Reflector",red,2.025*s,.966,6.244,.453,.119,.052)
        if striped then
            part("Blue",blue,x,2.56,6.113,2.006,.311,.031)
            part("Yellow",gold,x,2.252,6.113,2.006,.305,.031)
        end
    end
    lettering(1,true,-1.825,3.459,.209)
    part("Rear badge",chrome,1.463,2.967,6.132,.674,.143,.044,nil,metal)
    for j=-1,1 do
        part("Mark",shade,1.46+j*.155,2.965,6.16,.071,.103,.015,A(0,0,-.415))
    end
    part("Handle",black,.371,2.002,6.127,.562,.133,.107)
    part("Latch",steel,.376,2.021,6.187,.472,.055,.036)
    part("Plate light",dark,0,1.943,6.157,1.42,.086,.144)
    lamp(part("High stop",red,0,4.795,6.112,1.024,.091,.052),"stop",rgb(255,50,36))
    round("Exhaust",steel,-1.473,.598,5.916,.807,.204,metal,A(0,pi/2,0))
    round("Exhaust hollow",black,-1.473,.598,6.326,.024,.153,nil,A(0,pi/2,0))
    plate(6.124,false)
    body.WorldPivot=CFrame.identity

    -- Шины с плечиками, стальной диск, вентиляционные отверстия, ступица.
    for i,z in ipairs(axles) do
        for _,s in ipairs(sides) do
            parent=make("Model",container,{Name=(i==1 and "Front" or "Rear")..(s==1 and "R" or "L")})
            local function disc(n,c,x,w,d,m) return round(n,c,s*x,0,0,w,d,m) end
            disc("Tire tread",rubber,0,.526,2*radius)
            disc("Shoulder",rubber,0,.634,1.805)
            disc("Sidewall",dark,0,.674,1.689)
            disc("Bead",rubber,0,.706,1.538)
            disc("Rim lip",rim,.361,.064,1.208,metal)
            disc("Dish",steel,.387,.054,1.114,metal)
            disc("Wheel face",rim,.414,.022,.964,metal)
            for j=0,9 do
                local t=j*pi/5
                round("Vent",rubber,s*.429,.403*math.cos(t),.403*math.sin(t),.025,.134)
            end
            disc("Hub ring",steel,.436,.06,.577,metal)
            disc("Hub cap",dark,.478,.052,.359)
            for j=0,4 do
                local t=j*2*pi/5
                round("Bolt",chrome,s*.478,.227*math.cos(t),.227*math.sin(t),.062,.071,metal)
            end
            disc("Center",rim,.508,.024,.164,metal)
            parent.WorldPivot=CFrame.identity
            local at=CF(s*track*scale,radius*scale,z*scale)
            parent:PivotTo(at)
            table.insert(rig.wheels,{model=parent,at=at,steer=i==1})
        end
    end
    return rig
end

-- Биплан из бочки по четырём референсам. Ось винта совпадает с локальной -Z.
-- Кокпит, пилот и винт независимы. Внешние картинки не запрашиваются.
local function biplane(container,s,preview)
    local rig={root=container,lamps={},scale=s,kind=2}
    local body=make("Model",container,{Name="Biplane"})
    local hub=make("Model",container,{Name="Propeller"})
    local pilot=make("Model",container,{Name="Pilot"})
    rig.body,rig.prop,rig.pilot=body,hub,pilot
    local parent=body
    local blue,ochre=rgb(33,127,202),rgb(245,188,42)
    local steel,alloy,matte=rgb(80,88,91),rgb(180,188,190),rgb(35,39,41)
    local spruce,birch,edge=rgb(163,110,66),rgb(214,176,120),rgb(112,73,43)
    local cream,brass=rgb(224,226,210),rgb(224,170,72)
    local wood=material.Wood
    local function part(name,col,at,x,y,z,mat,cyl)
        local p=Instance.new("Part")
        p.Name=name
        if cyl then p.Shape=Enum.PartType.Cylinder end
        p.Anchored=true
        p.CanCollide=false
        p.CanTouch=false
        p.CanQuery=false
        p.CastShadow=not preview and math.min(x,y,z)>.055
        p.Size=V(x,y,z)*s
        p.CFrame=CF(at.Position*s)*CFrame.fromMatrix(ZERO,at.RightVector,at.UpVector,-at.LookVector)
        p.Material=mat or smooth
        p.Color=col
        p.TopSurface=Enum.SurfaceType.Smooth
        p.BottomSurface=Enum.SurfaceType.Smooth
        p.Parent=parent
        return p
    end
    local function box(n,c,x,y,z,w,h,d,m,r)
        return part(n,c,CF(x,y,z)*(r or CFrame.identity),w,h,d,m)
    end
    local function disc(n,c,x,y,z,d,t,m)
        return part(n,c,CF(x,y,z)*A(0,pi/2,0),t,d,d,m or metal,true)
    end
    local function beam(n,c,a,b,w,h,m)
        return part(n,c,CFrame.lookAt((a+b)*.5,b),w,h,(b-a).Magnitude,m)
    end
    local sides={-1,1}
    local cy=1.65
    -- Faceted rolled sheet with a cut-out for the seat.
    for j=0,23 do
        local theta=(j+.5)*pi/12
        local ny,nx=math.cos(theta),math.sin(theta)
        local function panel(a,b)
            local length=b-a
            local at=CF(nx*1.16,cy+ny*1.16,(a+b)*.5)*A(0,0,-theta)
            part("Drum",ny>0 and blue or ochre,at,.312,.067,length,metal)
            if ny>.77 then part("Lining",matte,at*CF(0,-.045,0),.305,.03,length) end
        end
        if ny>.58 then panel(-1.91,-.44) panel(1.39,1.85)
        else panel(-1.91,1.85) end
    end
    for _,z in ipairs({-1.88,-.495,1.46,1.84}) do
        for j=0,15 do
            local t=(j+.5)*pi/8
            local at=CF(0,cy,z)*A(0,0,t)*CF(0,1.195,0)
            part("Rolled seam",steel,at,.49,.052,.075,metal)
        end
    end
    disc("Rear rim",alloy,0,cy,1.90,2.38,.074)
    disc("Yellow drum end",ochre,0,cy,1.95,2.25,.04)
    disc("Back rib",brass,0,cy,1.976,1.93,.035)
    disc("Inner",ochre,0,cy,1.996,1.8,.028)
    disc("Drain",steel,.44,cy-.62,2.03,.22,.07)
    disc("Plug",matte,.44,cy-.62,2.077,.132,.051)
    disc("Rim",steel,0,cy,-1.932,2.403,.073)
    disc("White nose",cream,0,cy,-1.978,2.276,.065)
    disc("Recess",matte,0,cy,-2.034,.724,.126)
    disc("Motor",alloy,0,cy,-2.124,.535,.176)
    disc("Bearing",matte,0,cy,-2.223,.35,.147)
    for j=0,7 do
        local a=(j+.5)*pi/4
        disc("Rivet",steel,math.cos(a)*1.01,cy+math.sin(a)*1.01,-2.024,.083,.045)
    end
    disc("Bung",steel,0,.81,-2.031,.257,.069)
    disc("Bung center",matte,0,.81,-2.072,.162,.04)
    box("Seat",matte,0,1.92,.55,1.67,.24,1.70)
    box("Backrest",rgb(81,58,43),0,2.38,1.244,1.613,1.2,.18,nil,A(-.14,0,0))
    box("Dash",steel,0,2.575,-.444,1.432,.299,.123)
    for _,x in ipairs({-.34,0,.34}) do
        disc("Dial",matte,x,2.594,-.358,.223,.055)
        box("Needle",ink,x,2.61,-.322,.021,.131,.016,nil,A(0,0,x*2+.23))
    end
    box("Stick",matte,0,2.496,-.048,.098,.78,.092,metal,A(.13,0,0))
    box("Yoke",steel,0,2.845,.022,1.242,.077,.082,metal)
    -- Separate planks, curved-looking tips, bracing, tie straps and skids.
    for _,level in ipairs({.315,2.952}) do
        local top=level>1
        local span=top and 9.14 or 8.86
        local z=top and -1.02 or -.74
        for j=-1,1 do
            local board=top and (j==0 and spruce or birch) or (j==0 and birch or spruce)
            box("Plank",board,0,level,z+j*.392,span-.22*math.abs(j),.105,.384,wood)
        end
        for _,sign in ipairs(sides) do
            local x=sign*(span*.5-.46)
            box("Wing band",blue,x,level,z,.231,.128,1.146)
            box("Wing tip",ochre,x+sign*.206,level,z,.175,.128,1.11)
            for _,u in ipairs({1.345,3.407}) do
                box("Bracket",steel,sign*u,level,z,.112,.129,1.083,metal)
                for _,d in ipairs({-.396,.396}) do
                    box("Bolt",alloy,sign*u,level+.075,z+d,.079,.031,.083,metal)
                end
            end
        end
    end
    for _,sign in ipairs(sides) do
        for _,d in ipairs({-.404,.404}) do
            beam("Strut",matte,V(sign*3.407,.37,-.74+d),V(sign*3.407,2.908,-1.02+d),.061,.071,metal)
        end
        beam("Tension wire",steel,V(sign*1.16,.393,-.41),V(sign*3.405,2.932,-.652),.025,.025,metal)
        beam("Cabane",steel,V(sign*.816,2.493,-1.28),V(sign*1.345,2.91,-1.28),.086,.092,metal)
        beam("Runner leg",steel,V(sign*.85,.084,.945),V(sign*.674,.738,.753),.112,.105,metal)
        box("Ski",edge,sign*.85,.059,0,.23,.118,2.86,wood)
        box("Ski nose",birch,sign*.85,.145,-1.588,.226,.103,.415,wood,A(.46,0,0))
        box("Riser",steel,sign*.85,.21,-.714,.146,.204,.214,metal)
        box("Coaming",matte,sign*.985,2.279,.477,.12,.099,1.81)
        box("Grip",black,sign*.526,2.88,.048,.118,.292,.11)
        local c=sign<0 and rgb(252,53,43) or rgb(56,234,147)
        local p=box("Wing light",cream,sign*4.566,2.966,-1.02,.089,.129,.232)
        table.insert(rig.lamps,{p=p,mode="drl",on=c,off=cream})
    end
    local light=disc("Tail light",cream,0,cy+.852,2.044,.149,.063)
    table.insert(rig.lamps,{p=light,mode="tail",on=rgb(254,74,60),off=cream})

    parent=hub
    for i=0,3 do
        local twist=A(0,0,i*pi/2)*A(0,.18,0)
        part("Blade root",steel,twist*CF(0,.314,0),.143,.515,.066,metal)
        part("Blade",matte,twist*CF(.034,.88,0),.226,.94,.068,metal)
        part("Blade stripe",cream,twist*CF(.034,1.216,0),.23,.049,.072)
        part("Blade tip",ochre,twist*CF(.034,1.374,0),.21,.154,.075)
    end
    disc("Spinner",steel,0,0,0,.447,.225)
    disc("Hub boss",brass,0,0,-.135,.321,.114)
    disc("Locknut",black,0,0,-.222,.143,.078)
    rig.at=CF(0,cy*s,-2.361*s)

    -- Миниатюрный пилот по присланным кадрам: тёмная толстовка, жилет, короткая стрижка и борода.
    parent=pilot
    local jacket,hood,cuff=rgb(53,66,55),rgb(65,79,63),rgb(40,52,47)
    local vest,pocket,belt=rgb(141,126,92),rgb(160,146,109),rgb(99,95,71)
    local skin,shade=rgb(206,150,112),rgb(181,121,91)
    local hair,beard,salt=rgb(49,39,34),rgb(75,60,51),rgb(111,96,79)
    box("Jacket",jacket,0,2.969,.698,1.565,1.408,.782,nil,A(-.11,0,0))
    box("Hood",hood,0,3.413,1.082,1.28,.627,.526,nil,A(.26,0,0))
    box("Hood fold",cuff,0,3.566,1.18,1.147,.156,.396)
    box("Shirt",cuff,0,3.633,.615,.848,.321,.672)
    box("Vest",vest,0,3.038,.248,1.361,1.04,.251,nil,A(-.104,0,0))
    box("Back panel",belt,0,2.921,1.134,1.394,1.089,.179)
    for j=0,2 do
        box("Webbing",pocket,0,2.84+j*.164,.088,1.202,.061,.092)
        box("Back strap",vest,0,2.805+j*.135,1.239,1.26,.058,.051)
    end
    for _,q in ipairs(sides) do
        box("Strap",belt,.562*q,3.506,.564,.222,.289,.928,nil,A(-.093,0,0))
        box("Buckle",steel,.562*q,3.441,.061,.193,.144,.069,metal)
        box("Pouch",vest,q*.343,2.721,.024,.604,.473,.226)
        box("Flap",pocket,q*.343,2.851,-.107,.608,.169,.069)
        box("Snap",belt,q*.343,2.808,-.155,.083,.084,.046)
        local shoulder=V(.846*q,3.392,.757)
        local elbow=V(1.078*q,2.654,.703)
        local wrist=V(.68*q,2.837,.163)
        beam("Sleeve",jacket,shoulder,elbow,.499,.512)
        box("Shoulder",hood,.879*q,3.342,.741,.464,.441,.547,nil,A(0,0,q*.18))
        beam("Forearm",hood,elbow,wrist,.428,.454)
        box("Elbow",jacket,elbow.X,elbow.Y,elbow.Z,.402,.427,.43)
        beam("Cuff",cuff,wrist,wrist+(elbow-wrist)*.21,.464,.447)
        box("Hand",skin,q*.578,2.881,.102,.286,.269,.298,nil,A(0,q*.28,0))
        box("Thumb",shade,q*.443,2.958,.06,.114,.125,.186)
    end
    box("Neck",shade,0,3.743,.612,.57,.45,.524)
    local face=CF(0,4.193,.548)*A(-.065,-.14,0)
    local function head(n,col,x,y,z,w,h,d,rot)
        return part(n,col,face*CF(x,y,z)*A(0,0,rot or 0),w,h,d)
    end
    head("Head",skin,0,.028,0,.951,.862,.833)
    head("Jaw",beard,0,-.357,-.037,.85,.351,.853)
    head("Chin",beard,0,-.488,-.196,.672,.183,.596)
    head("Muzzle",skin,0,-.241,-.438,.575,.198,.082)
    head("Hair",hair,0,.472,.022,.976,.215,.865)
    head("Crown",hair,0,.574,.069,.805,.104,.734)
    head("Hairline",hair,-.018,.366,-.401,.721,.107,.079,-.027)
    head("Nape",hair,0,.19,.382,.963,.59,.201)
    for _,q in ipairs(sides) do
        head("Temple",hair,.456*q,.276,.047,.128,.39,.756)
        head("Ear",shade,.495*q,-.069,.01,.129,.268,.173)
        head("Sideburn",beard,.452*q,-.055,-.252,.082,.393,.176)
        head("Whiskers",beard,.386*q,-.234,-.395,.148,.255,.111,q*.24)
        head("Grey",salt,.46*q,-.24,-.343,.052,.142,.135)
        head("Brow",hair,.207*q,.101,-.438,.307,.076,.073,.12*q)
        head("Eyes",cream,.211*q,.006,-.438,.223,.091,.047)
        head("Iris",rgb(76,67,49),.197*q,.005,-.469,.092,.093,.027)
        head("Pupil",black,.197*q,.012,-.488,.051,.064,.023)
        head("Catchlight",ink,.197*q-.016,.031,-.504,.022,.023,.016)
        head("Moustache",beard,.113*q,-.254,-.493,.253,.083,.062,-q*.165)
    end
    head("Bridge",skin,0,-.062,-.458,.12,.237,.115)
    head("Nose",shade,0,-.141,-.497,.193,.123,.14)
    head("Mouth",rgb(91,46,38),0,-.335,-.492,.323,.042,.032)
    head("Lower lip",shade,0,-.369,-.493,.225,.038,.038)
    body.WorldPivot=CFrame.identity
    pilot.WorldPivot=CFrame.identity
    hub.WorldPivot=CFrame.identity
    hub:PivotTo(rig.at*A(0,0,.334))
    return rig
end

local function illuminate(rig,on,braking,reversing)
    if rig.head==on and rig.stop==braking and rig.reverse==reversing then return end
    rig.head,rig.stop,rig.reverse=on,braking,reversing
    local states={drl=on,head=on,fog=on,tail=on,stop=braking,reverse=reversing}
    for _,l in ipairs(rig.lamps) do
        local lit=states[l.mode]
        l.p.Material=lit and neon or (l.mode=="fog" and metal or smooth)
        l.p.Color=lit and l.on or l.off
        if l.light then l.light.Enabled=lit end
    end
end

-- Прячем только локальный аватар. Сохраняем исходные значения в том числе
-- для аксессуаров и инструментов, появившихся уже после включения.
local function visibility()
    local current,added,removing
    local changes={}
    local function hide(o)
        if changes[o] then return end
        local prop,value
        if o:IsA("BasePart") or o:IsA("Decal") then
            prop,value="LocalTransparencyModifier",1
        elseif o:IsA("ParticleEmitter") or o:IsA("Trail") or o:IsA("Beam")
            or o:IsA("Fire") or o:IsA("Sparkles") or o:IsA("Smoke")
            or o:IsA("BillboardGui") or o:IsA("SurfaceGui") or o:IsA("Highlight")
            or o:IsA("Light") then
            prop,value="Enabled",false
        elseif o:IsA("ForceField") then
            prop,value="Visible",false
        end
        if not prop then return end
        pcall(function()
            local old=o[prop]
            o[prop]=value
            changes[o]={prop,old,value}
        end)
    end
    local function restore(o)
        local entry=changes[o]
        if not entry then return end
        changes[o]=nil
        pcall(function()
            if o[entry[1]]==entry[3] then o[entry[1]]=entry[2] end
        end)
    end
    local function release()
        if added then added:Disconnect() end
        if removing then removing:Disconnect() end
        current,added,removing=nil,nil,nil
        for o in pairs(changes) do restore(o) end
    end
    local function mask(char)
        if current~=char then
            release()
            current=char
            added=char.DescendantAdded:Connect(hide)
            removing=char.DescendantRemoving:Connect(restore)
            for _,o in ipairs(char:GetDescendants()) do hide(o) end
        else
            -- Штатная камера Roblox также обновляет прозрачность деталей.
            for o,entry in pairs(changes) do
                if entry[1]=="LocalTransparencyModifier" and o[entry[1]]~=1 then
                    o[entry[1]]=1
                end
            end
        end
    end
    return mask,release
end

local function damp(value,target,rate,dt)
    return value+(target-value)*(1-math.exp(-rate*dt))
end

-- Roblox Creator Store sound effects. IDs stay strings (some exceed 14 digits).
-- One local voice per cue, with a second asset for critical sounds. No shared
-- SoundService settings, remote requests, polling coroutines or delayed callbacks.
local sounds={
    --                 asset ID            level loop   fallback ID
    click=       {"9119730203",           .19, false, "9120103801"},
    relay=       {"9120103801",           .29, false, "9119730203"},
    fabric=      {"9113823112",           .39, false, "89324614728402"},
    latch=       {"9125626478",           .40, false, "9116534247"},
    chime=       {"8152502771",           .19, false, "121104674827837"},
    door=        {"132829634734801",      .47, false, "9114151207"},
    handle=      {"9120375852",           .28, false, "9120103801"},
    ignition=    {"5830481291",           .44},
    diesel=      {"93894279029996",       .46, true,  "6667206753"},
    drive=       {"6667206505",           .40, true,  "127337768162638"},
    brake=       {"100629505985705",      .25, false, "109856529704837"},
    horn=        {"9120385543",           .55},
    touchdown=   {"9116534247",           .37, false, "9125626478"},
    propeller=   {"9061990302",           .52, true,  "6667206432"},
    wind=        {"6110983692",           .32, true,  "108780908532387"},
    launch=      {"9126229490",           .50, false, "9126229124"},
    drone=       {"114037851906101",      .37, true,  "9061990302"},
    bikeEngine=  {"6667206432",           .44, true,  "6667206505"},
    piston=      {"6667206432",           .29, true,  "6667206505"},
    static=      {"8028069841",           .23, true,  "4498107260"},
    rifle=       {"9114727096",           .70, false, "9114727327"},
    cannon=      {"9113189096",           .75, false, "9113178500"},
    impact=      {"9120705982",           .50, false, "9126229490"},
    boom=        {"9117876319",           .73, false, "9125402735"},
    fragments=   {"9125664415",           .31, false, "9116546325"}
}
local soundSets={
    {"door","handle","ignition","diesel","drive","brake","horn","wind"},
    {"ignition","propeller","wind","touchdown"},
    {"launch","drone","piston","wind","static","impact","boom","fragments"}
}
local function garageAudio(api,volume)
    local self={volume=volume}
    local folder,voices,playing=nil,{},{}
    local clock=0
    local provider
    pcall(function() provider=game:GetService("ContentProvider") end)
    local function stop(v)
        playing[v]=nil
        v.pending,v.started,v.gain=nil,false,0
        if v.sound then
            pcall(function()
                v.sound.Volume=0
                v.sound:Stop()
            end)
        end
    end
    local function build(key)
        local def=sounds[key]
        if not folder then folder=make("Folder",workspace,{Name="TCK_LocalAudio"}) end
        local s=make("Sound",folder,{Name=key,SoundId="rbxassetid://"..def[1],
            Looped=def[3] or false,Volume=0})
        local v={key=key,sound=s,def=def,gain=0,rate=1,requested=clock}
        if key=="drone" or key=="wind" or key=="piston" or key=="diesel" then
            pcall(function()
                v.eq=make("EqualizerSoundEffect",s,{HighGain=key=="wind" and -5 or -2,
                    MidGain=key=="wind" and -3 or 0,LowGain=key=="diesel" and 2 or 0})
            end)
        end
        return v
    end
    local function voice(key)
        if self.closed or self.volume==0 then return end
        local v=voices[key]
        if v==nil then
            local ok,result=pcall(build,key)
            v=ok and result or false
            voices[key]=v
        end
        return v
    end
    -- Start loading when the model is selected, never from a blocking input handler.
    local function backup(v)
        if v.def[4] and not v.backup then
            v.backup=true
            v.sound.SoundId="rbxassetid://"..v.def[4]
            v.started=false
        end
    end
    local function warm(keys)
        local batch,byId={},{}
        for _,key in ipairs(keys) do
            local v=voice(key)
            if v and not v.warmed then
                v.warmed=true
                table.insert(batch,v.sound)
                byId[v.sound.SoundId]=v
            end
        end
        if provider and #batch>0 then
            api:Spawn(function()
                if self.closed then return end
                pcall(function()
                    provider:PreloadAsync(batch,function(id,status)
                        if self.closed or status~=Enum.AssetFetchStatus.Failure then return end
                        local v=byId[id]
                        if v and not v.sound.IsLoaded then backup(v) end
                    end)
                end)
            end)
        end
    end
    function self:prepare(kind)
        warm({"click","relay","chime","latch","fabric","bikeEngine","rifle","cannon"})
        warm(soundSets[kind==4 and 3 or kind])
    end
    -- A late click or launch is worse than a missed cue. Pending events expire
    -- quickly and are discarded on exit, death, mute or addon unload.
    function self:one(key,gain,rate,delay,length)
        local v=voice(key)
        if not v or (v.cooldown and clock<v.cooldown) then return end
        v.cooldown=clock+(key=="horn" and .85 or key=="brake" and 1.15 or .06)
        if playing[v] then stop(v) end
        v.pending=clock+(delay or 0)
        v.expire=v.pending+(key=="click" and .18 or .44)
        v.length=length
        v.gain,v.rate=gain or 1,rate or 1
        playing[v]=true
    end
    -- Reuse a short pool of spatial voices. Consecutive reports can overlap
    -- without cutting off the preceding tail or following a moving shooter.
    local reports={}
    function self:report(key,at)
        if self.closed or self.volume==0 then return end
        local camera=workspace.CurrentCamera
        local distance=camera and (camera.CFrame.Position-at).Magnitude or 0
        if distance>640 then return end
        local pool=reports[key]
        if not pool then pool={index=0} reports[key]=pool end
        pool.index=pool.index%6+1
        local v=pool[pool.index]
        if not v then
            v=build(key)
            pool[pool.index]=v
            v.point=make("Part",folder,{Name="Report",Anchored=true,Transparency=1,CanCollide=false,
                CanTouch=false,CanQuery=false,CastShadow=false,Size=V(.05,.05,.05)})
            v.sound.Parent=v.point
            v.sound.RollOffMinDistance=25 v.sound.RollOffMaxDistance=640
            pcall(function()
                v.eq=make("EqualizerSoundEffect",v.sound,{LowGain=1.6})
                make("ReverbSoundEffect",v.sound,{DecayTime=.54,Density=.64,Diffusion=.8,WetLevel=-15,DryLevel=0})
            end)
        end
        if playing[v] then stop(v) end
        v.point.CFrame=CF(at)
        v.pending=clock+math.min(.45,distance/1220)
        v.expire=v.pending+.27
        v.gain=key=="cannon" and .54 or .64
        v.rate=.961+math.random()*.078
        v.length=key=="rifle" and .53 or .78
        v.high=-math.min(19,distance*.06)
        playing[v]=true
    end
    local function loop(key,gain,rate,dt,high)
        local v=voice(key)
        if not v then return end
        v.gain=damp(v.gain,gain,11,dt)
        v.rate=damp(v.rate,rate,8,dt)
        if v.eq and high then v.high=high end
        if v.gain>.002 then playing[v]=true
        elseif playing[v] then stop(v) end
    end
    -- Spatial motor lives on each aircraft, including a teammate's. The wind
    -- channel belongs to the viewer and is released on leaving the feed.
    function self:scout(r,dt,viewing)
        if self.closed or self.volume==0 or not r.launched or r.broken then
            if r.motor then r.motor:Stop() r.motor:Destroy() r.motor=nil end
            r.motorAt=nil
            return
        end
        local p=r.base.Position
        local d=r.motorAt and (p-r.motorAt)/math.max(.001,dt) or ZERO
        r.motorAt=p
        if not r.motor then
            r.motor=make("Sound",r.core,{Name="Scout rotors",SoundId="rbxassetid://"..sounds.drone[1],
                Looped=true,Volume=0,PlaybackSpeed=.76,RollOffMinDistance=6,RollOffMaxDistance=94})
            r.motorSince=clock r.backup=false
            r.motor:Play()
        end
        local s=r.motor
        if s.IsLoaded==false and not r.backup and clock-r.motorSince>3 then
            r.backup=true
            s.SoundId="rbxassetid://"..sounds.drone[4]
            s:Play()
        end
        local speed=clamp(d.Magnitude/60,0,1)
        local load=clamp(.65*speed+clamp(d.Y/49,-1,1)*.35,-.3,1)
        local pitch=1.09+.49*load+.014*math.sin(11*clock+r.id)
        s.PlaybackSpeed=damp(s.PlaybackSpeed,pitch,6,dt)
        s.Volume=damp(s.Volume,self.volume*(viewing and .19 or .245)*(1+speed*.61),7,dt)
        if viewing then loop("wind",.57*speed*speed,.72+.58*speed,dt,-7) end
    end
    function self:leaveScout(lost)
        if voices.wind then stop(voices.wind) end
        self:one(lost and "chime" or "relay",.76,lost and .54 or .78,0,.4)
    end
    function self:motor(speed,gas,dt)
        local load=clamp(abs(speed)/61,0,1)
        local gear=math.floor(load*3.85)
        loop("bikeEngine",.53+load*.35,.72+.81*load+.25*(load*3.85-gear)+.18*abs(gas),dt)
    end
    function self:parkBike()
        if voices.bikeEngine then stop(voices.bikeEngine) end
    end
    function self:stop()
        for v in pairs(playing) do stop(v) end
    end
    function self:destroy()
        self.closed=true
        self:stop()
        if folder then folder:Destroy() folder=nil end
    end
    function self:set(level,kind)
        self.volume=level
        if level==0 then self:stop()
        else self:prepare(kind) self:one("click") end
    end
    local function updateVoice(v)
        local s=v.sound
        if v.pending and clock>v.expire then stop(v) return end
        if s.IsLoaded==false then
            if clock-v.requested>3 then backup(v) end
            return
        end
        local fade=1
        if v.pending then
            if clock<v.pending then return end
            v.pending=nil
            v.ends=v.length and (clock+v.length)
        elseif not v.def[3] then
            if not s.IsPlaying or (v.ends and clock>=v.ends) then stop(v) return end
            if v.ends then fade=clamp((v.ends-clock)/.16,0,1) end
        end
        if v.high and v.eq then v.eq.HighGain=v.high end
        s.PlaybackSpeed=clamp(v.rate,.5,2)
        s.Volume=self.volume*v.def[2]*v.gain*fade
        if not v.started then
            s:Play()
            v.started=true
        end
    end
    local function van(m,dt)
        local speed=abs(m.speed)
        local load=clamp(speed/48,0,1)
        local running=clamp((m.audioAge-.38)/.78,0,1)
        loop("diesel",running*(.90-.63*load),.92+.40*load,dt)
        loop("drive",running*load,.62+load*.52+clamp((speed-m.lastSpeed)*.04,-.11,.12),dt)
        loop("wind",.31*load*load,.58+.45*load,dt,-14)
        if m.brake>0 and not m.braking and m.lastSpeed>9 then
            self:one("brake",clamp(m.lastSpeed/20,.32,1),.94,0,.68)
        end
        if m.speed< -1.5 and clock>=m.reverseAt then
            self:one("chime",.78,.85)
            m.reverseAt=clock+.95
        end
        m.braking=m.brake>0
        m.lastSpeed=speed
    end
    local function plane(m,dt)
        local airspeed=clamp(m.speed/91,0,1)
        local rpm=clamp(.76*airspeed+.24*abs(m.lift)/30,0,1)
        loop("propeller",clamp(m.audioAge/.85,0,1)*(.51+.47*rpm),.64+.81*rpm,dt)
        loop("wind",clamp(airspeed*.74+math.max(0,abs(m.lift)-.7)/60,0,1),.74+airspeed*.61,dt,-5)
    end
    local function geran(f,dt)
        if f.shot then return end
        local power=clamp(f.speed/(f.quad and 101 or 151.5),0,1)
        local external=f.chase
        local interference=not f.clean and not external
        local glitch=interference and f.t<f.glitchUntil
        local tone=external and -1 or (interference and -8 or -3)
        local presence=glitch and .28 or (external and 1 or .73)
        local rpm=.64+power*.69+math.sin(f.t*9)*.009
        loop("drone",presence,f.quad and 1.17+power*.78 or rpm,dt,tone)
        loop("piston",f.quad and 0 or presence*(.55+power*.45),.79+.67*power,dt,tone)
        loop("wind",(.12+power*.8)*(external and .65 or 1),.69+power*.78,dt,external and -3 or -7)
        loop("static",interference and (glitch and 1 or .022+.78*(1-f.signal)^1.55) or 0,1,dt)
    end
    function self:step(dt,m,f)
        if self.closed or self.volume==0 then return end
        clock=clock+dt
        if f then geran(f,dt)
        elseif m then
            m.audioAge=m.audioAge+dt
            if m.flight then plane(m,dt) else van(m,dt) end
        end
        for v in pairs(playing) do
            local ok=pcall(updateVoice,v)
            if not ok then
                stop(v)
                voices[v.key]=false
            end
        end
    end
    return self
end


local function wheelPose(rig,base,spin,steer,pitch,roll)
    local pivot=1.37*rig.scale
    rig.body:PivotTo(base*CF(0,pivot,0)*A(pitch,0,roll)*CF(0,-pivot,0))
    local rotation=A(spin,0,0)
    local front=A(0,steer,0)*rotation
    for _,wheel in ipairs(rig.wheels) do
        wheel.model:PivotTo(base*wheel.at*(wheel.steer and front or rotation))
    end
end

local function height(hum,root,char)
    local h=root.Size.Y*.5+hum.HipHeight
    if hum.RigType==Enum.HumanoidRigType.R6 then
        local leg=char:FindFirstChild("Left Leg") or char:FindFirstChild("Right Leg")
        h=h+(leg and leg.Size.Y or 2)
    end
    return clamp(h,.4,20)
end


-- Cosmetic pieces never take part in simulation or world queries.
local mint,navy,muted=rgb(95,235,198),rgb(13,22,32),rgb(163,188,207)
local function piece(parent,name,c,at,size,mat,shape)
    local p=Instance.new(shape=="wedge" and "WedgePart" or "Part")
    p.Name=name
    if shape and shape~="wedge" then p.Shape=shape end
    p.Anchored=true
    p.CanCollide=false
    p.CanTouch=false
    p.CanQuery=false
    p.CastShadow=math.min(size.X,size.Y,size.Z)>.07
    p.Size=size
    p.CFrame=at
    p.Color=c
    p.Material=mat or smooth
    p.TopSurface=Enum.SurfaceType.Smooth
    p.BottomSurface=Enum.SurfaceType.Smooth
    p.Parent=parent
    return p
end
local function rod(parent,name,c,a,b,w,h)
    return piece(parent,name,c,CFrame.lookAt((a+b)*.5,b),V(w,h,(a-b).Magnitude),metal)
end
local launchMount=CF(0,2.38,0)*A(.21,0,0)
local function dronePose(rig,frame,spin)
    rig.body:PivotTo(frame)
    if rig.rotors then
        for _,r in ipairs(rig.rotors) do
            r.hub:PivotTo(frame*r.at*A(0,spin*r.dir,0))
        end
    else
        rig.prop:PivotTo(frame*CF(0,0,2.57)*A(0,0,spin))
    end
end

local function quad(container)
    local rack=make("Model",container,{Name="FPV pad"})
    local body=make("Model",container,{Name="Quad"})
    local prop=make("Model",container,{Name="Rotors"})
    local rig={body=body,prop=prop,rack=rack,root=container,scale=1,lamps={},rotors={},
        mount=CF(0,.59,0)}
    local carbon,steel,teal=rgb(31,35,41),rgb(118,129,138),rgb(39,124,141)
    local blue,yellow=rgb(17,107,223),rgb(255,208,37)
    local cyl=Enum.PartType.Cylinder
    piece(body,"Payload",rgb(78,87,61),CF(0,-.303,-.05)*A(0,pi/2,0),V(1.38,.36,.36),metal,cyl)
    for _,q in ipairs(sides) do piece(body,"Clamp",steel,CF(0,-.303,-.05+.43*q)*A(0,pi/2,0),V(.083,.384,.384),metal,cyl) end
    piece(body,"Cap",rgb(81,93,61),CF(0,-.303,-.738),V(.35,.35,.36),metal,Enum.PartType.Ball)
    piece(rack,"Mat",carbon,CF(0,.04,0),V(3.2,.08,3.2))
    for _,q in ipairs(sides) do
        piece(rack,"Edge",q<0 and blue or yellow,CF(q*1.48,.088,0),V(.11,.024,3))
        piece(rack,"Mark",ink,CF(0,.088,1.35*q),V(1.05,.023,.05))
        piece(body,"Deck",carbon,CF(0,q*.104,0),V(.53,.047,1.12),metal)
        piece(body,"Strap",black,CF(0,.22,q*.249),V(.451,.276,.091))
        piece(body,"Rail",teal,CF(q*.239,-.177,0),V(.066,.14,.72),metal)
        piece(body,"Foot",black,CF(q*.239,-.265,0),V(.105,.058,.81))
        piece(body,"Battery lead",q>0 and red or black,CF(q*.067,.18,.48)*A(.57,0,0),V(.047,.046,.33))
        for _,d in ipairs(sides) do
            local x,z=.81*q,.764*d
            local at=CF(x,.16,z)
            rod(body,"Carbon arm",carbon,V(q*.12,-.06,d*.13),V(x,-.06,z),.149,.079)
            rod(body,"Motor lead",teal,V(q*.18,-.012,d*.17),V(x,-.012,z),.049,.021)
            piece(body,"Standoff",steel,CF(q*.218,0,d*.37),V(.043,.211,.043),metal)
            for i,c in ipairs({black,steel,teal,carbon}) do
                piece(body,"Bell",c,CF(x,-.063+i*.049,z)*A(0,0,pi/2),V(.047,.231,.231),metal,cyl)
            end
            local hub=make("Model",prop,{Name="Tri-blade"})
            for k=0,2 do
                local twist=A(0,2*pi*k/3,0)*CF(0,0,-.339)*A(0,.115,.18*q*d)
                piece(hub,"Airfoil",carbon,twist,V(.132,.026,.606))
                piece(hub,"Paint",d<0 and yellow or blue,twist*CF(0,0,-.263),V(.136,.028,.074))
            end
            piece(hub,"Nut",steel,CF(0,.021,0)*A(0,0,pi/2),V(.081,.109,.109),metal,cyl)
            hub.WorldPivot=CFrame.identity
            table.insert(rig.rotors,{hub=hub,at=at,dir=q*d})
        end
    end
    rig.led=piece(rack,"Link",mint,CF(0,.103,1.498),V(.34,.04,.063),neon)
    piece(body,"Battery",rgb(65,78,94),CF(0,.231,0),V(.423,.211,.811))
    piece(body,"Connector",yellow,CF(0,.091,.627),V(.201,.101,.132))
    piece(body,"Stack",teal,CF(0,0,0),V(.452,.09,.643))
    piece(body,"Camera cage",black,CF(0,.04,-.505),V(.355,.33,.239))
    for i,c in ipairs({steel,black,rgb(54,128,165)}) do
        local lens=piece(body,"Optic",c,CF(0,.05,-.589-.049*i)*A(0,pi/2,0),V(.065,.31-.048*i,.31-.048*i),metal,cyl)
        lens.Reflectance=i==3 and .42 or .1
    end
    rod(body,"Aerial",steel,V(0,.05,.472),V(0,.844,.754),.032,.032)
    for i=0,3 do
        local z=.682+.035*math.sin(1.8*i)
        for j,c in ipairs({blue,yellow}) do
            piece(body,"UA pennant",c,CF(.065+.13*i,.843-.14*(j-1),z)*A(0,-.16*math.cos(1.8*i),-.04),
                V(.142,.141,.029))
        end
    end
    for i,c in ipairs({blue,yellow}) do
        piece(body,"UA stripe",c,CF(0,.343,(i-1.5)*.136),V(.37,.021,.136))
    end
    body.WorldPivot=CFrame.identity
    rack.WorldPivot=CFrame.identity
    dronePose(rig,rig.mount,.33)
    return rig
end
local function geran(container)
    local rack=make("Model",container,{Name="Launcher"})
    local body=make("Model",container,{Name="Geran"})
    local prop=make("Model",container,{Name="Pusher"})
    local rig={root=container,rack=rack,body=body,prop=prop,lamps={},scale=1}
    local olive,sand,slate=rgb(76,88,69),rgb(210,205,177),rgb(61,74,79)
    local trim=rgb(239,146,49)
    local cyl=Enum.PartType.Cylinder
    for _,q in ipairs(sides) do
        local x=q*.84
        piece(rack,"Skid",olive,CF(x,.26,0),V(.23,.24,5.65),metal)
        for _,z in ipairs({-2.22,2.22}) do
            piece(rack,"Foot",rubber,CF(x,.085,z),V(.64,.17,.72))
            piece(rack,"Anchor",steel,CF(x,.355,z),V(.35,.14,.53),metal)
            piece(rack,"Crossbar",olive,CF(0,.255,z+q*.17),V(2.42,.19,.16),metal)
            local top=(launchMount*CF(x,-.45,z)).Position
            rod(rack,"Brace",slate,V(x,.32,z*.55),top,.135,.14)
            rod(rack,"Strut",olive,V(x,.32,z),top,.17,.15)
            piece(rack,"Pin",rim,CF(top),V(.3,.18,.18),metal,cyl)
        end
        piece(rack,"Rail",slate,launchMount*CF(x,-.38,0),V(.18,.22,5.78),metal)
        piece(rack,"Track",chrome,launchMount*CF(x,-.255,0),V(.115,.045,5.7),metal)
        for i=0,3 do
            piece(rack,"Warning",trim,launchMount*CF(x+q*.095,-.38,2.12+i*.19)*A(-.4,0,0),V(.02,.23,.09))
        end
        for _,z in ipairs({-1.6,1.42}) do
            piece(rack,"Saddle",olive,launchMount*CF(q*.52,-.4,z),V(.65,.135,.24),metal)
        end
    end
    piece(rack,"Case",olive,CF(0,.67,2.21),V(1.33,.68,.78),metal)
    piece(rack,"Console",black,CF(0,.73,2.63),V(1.21,.43,.09))
    rig.led=piece(rack,"Status",mint,CF(-.27,.73,2.688),V(.48,.2,.04),neon)
    for i=1,3 do piece(rack,"Key",i==3 and trim or rim,CF(i*.15,.73,2.69),V(.09,.12,.05)) end
    rack.WorldPivot=CFrame.identity

    local function spindle(name,c,z,len,d,mat)
        return piece(body,name,c,CF(0,0,z)*A(0,pi/2,0),V(len,d,d),mat,cyl)
    end
    spindle("Fuselage",sand,-.22,4.62,.76)
    piece(body,"Fairing",sand,CF(0,0,-2.46),V(.755,.755,1.22),smooth,Enum.PartType.Ball)
    spindle("Nose band",trim,-2.36,.097,.78)
    spindle("Optic",black,-3,.12,.29,metal)
    spindle("Lens",sky,-3.067,.03,.203,metal).Reflectance=.35
    for _,z in ipairs({-1.68,.64,1.86}) do spindle("Seam",rim,z,.03,.772,metal) end
    spindle("Collar",trim,2.07,.26,.81,metal)
    spindle("Motor",black,2.32,.37,.45,metal)
    for j=0,3 do spindle("Fin",steel,2.21+j*.072,.03,.53,metal) end
    for _,q in ipairs(sides) do
        -- A tapered wing with its full chord at the centreline.
        piece(body,"Delta",sand,CF(q*1.83,0,-.31)*A(0,0,-q*pi/2),V(.155,3.54,4.06),smooth,"wedge")
        piece(body,"Elevon",sand,CF(q*1.89,0,1.87),V(3.42,.14,.28))
        piece(body,"Hinge",slate,CF(q*1.92,.074,1.726),V(3.31,.026,.043))
        rod(body,"Leading edge",olive,V(q*.19,0,-2.22),V(q*3.59,0,1.73),.081,.165)
        rod(body,"Stripe",slate,V(q*.52,.083,-1.23),V(q*2.83,.083,1.46),.13,.02)
        piece(body,"Band",trim,CF(q*2.85,0,1.87),V(.29,.156,.286))
        piece(body,"Winglet",olive,CF(q*3.52,.23,1.58)*A(0,0,-q*.1),V(.11,1.3,1.02),metal,"wedge")
        piece(body,"Tip",trim,CF(q*3.55,.37,2.04)*A(0,0,-q*.1),V(.14,1.02,.105))
        piece(body,"Vent",slate,CF(q*.385,0,1.66),V(.07,.24,.55),metal)
        for j=1,4 do
            piece(body,"Slot",black,CF(q*.425,0,1.3+.14*j)*A(.23,0,0),V(.025,.19,.05))
        end
        piece(prop,"Blade",black,CF(0,q*.45,0)*A(0,.32,0),V(.14,.81,.065),metal)
        piece(prop,"Tip",trim,CF(0,q*.815,0)*A(0,.32,0),V(.15,.081,.069))
    end
    piece(prop,"Spinner",steel,A(0,pi/2,0),V(.22,.255,.255),metal,cyl)
    body.WorldPivot=CFrame.identity
    prop.WorldPivot=CFrame.identity
    dronePose(rig,launchMount,.45)
    return rig
end

-- Brake lights illuminate the road. Wingtip vortices only appear at speed.
local function accents(rig)
    for _,lamp in ipairs(rig.lamps) do
        local p=lamp.p
        if p.Name=="Stop" or p.Name=="Backup" then
            lamp.light=make("PointLight",p,{Color=lamp.on,Range=5*rig.scale,
                Brightness=p.Name=="Stop" and 1.15 or .72,Enabled=false,Shadows=false})
        elseif p.Name=="Wing light" then
            rig.trails=rig.trails or {}
            -- AXAHUB API 9 has ColorSequence but no numeric sequence constructors.
            -- Use a fine, short ribbon when per-point transparency is unavailable.
            local width=NumberSequence and .055 or .017
            local a=make("Attachment",p,{Position=V(0,width,0)*rig.scale})
            local b=make("Attachment",p,{Position=V(0,-width,0)*rig.scale})
            local trail=make("Trail",p,{Attachment0=a,Attachment1=b,
                Color=ColorSequence.new(ink),Lifetime=NumberSequence and .38 or .18,
                MinLength=.08,FaceCamera=true,Enabled=false})
            if NumberSequence then trail.Transparency=NumberSequence.new(.59,1) end
            table.insert(rig.trails,trail)
        end
    end
end
local function vortices(rig,on)
    if rig.trails and rig.vortex~=on then
        rig.vortex=on
        for _,trail in ipairs(rig.trails) do trail.Enabled=on end
    end
end


-- An independent R6/R15 costume follows the animated limbs. Nothing is reparented
-- from the character or backpack, including layered clothing and newly worn gear.
local uniformParts={
    Head="head",Torso="chest",UpperTorso="chest",LowerTorso="belt",
    ["Left Arm"]="arm",["Right Arm"]="arm",["Left Leg"]="leg",["Right Leg"]="leg",
    LeftUpperArm="sleeve",RightUpperArm="sleeve",LeftLowerArm="forearm",RightLowerArm="forearm",
    LeftHand="glove",RightHand="glove",LeftUpperLeg="thigh",RightUpperLeg="thigh",
    LeftLowerLeg="shin",RightLowerLeg="shin",LeftFoot="boot",RightFoot="boot"
}
local function dressPart(parent,limb,kind)
    local group=make("Model",parent,{Name=limb.Name})
    -- The weave on Fabric overwhelms small parts at normal camera distances.
    -- Build the large colour fields first, then seams, overlapping flaps and hardware.
    local olive,sage,reed=rgb(83,89,65),rgb(127,124,91),rgb(60,70,53)
    local earth,sand,tape=rgb(91,74,57),rgb(150,138,103),rgb(116,107,78)
    local web,trim,sole=rgb(102,91,66),rgb(64,68,55),rgb(49,45,41)
    local leather,graphite=rgb(113,88,62),rgb(50,56,57)
    local size=limb.Size
    local w,h,d=size.X,size.Y,size.Z
    if kind=="head" then w,d=1.13*h,1.08*h end
    local function pad(name,c,x,y,z,sx,sy,sz,r,shape)
        local at=CF(w*x,h*y,d*z)
        local p=piece(group,name,c,r and at*r or at,V(w*sx,h*sy,d*sz),smooth,shape)
        p.CastShadow=false
        if c==olive or c==reed or c==web or c==sage then p.Material=material.Fabric end
        return p
    end
    local function round(name,c,y,rise,diameter,depth)
        return pad(name,c,0,y,0,rise*h/w,diameter*w/h,depth,A(0,0,pi/2),Enum.PartType.Cylinder)
    end
    local function flag(x,y,z,width,height)
        pad("Patch",trim,x,y,z,width+.046,height+.044,.043)
        pad("UA blue",rgb(31,113,215),x,y+height*.25,z-.029,width,height*.5,.024)
        pad("UA yellow",rgb(255,209,46),x,y-height*.25,z-.029,width,height*.5,.024)
    end
    local sign=limb.Name:sub(1,1)=="L" and -1 or 1
    if kind=="head" then
        round("Balaclava",graphite,-.028,.92,.966,1.01)
        round("Neck gaiter",reed,-.359,.29,1,1.075)
        round("Gaiter hem",olive,-.26,.066,1.018,1.09)
        pad("Face guard",trim,0,-.183,-.441,.565,.245,.21,A(.23,0,0))
        for i=0,2 do
            pad("Vent",graphite,0,-.144-i*.056,-.565+i*.013,.263-i*.034,.022,.03)
        end
        -- Layered crown, rolled rim, rail adapters and ear protectors.
        round("Helmet rim",web,.288,.106,1.225,1.302)
        round("Helmet",olive,.422,.224,1.212,1.283)
        round("Cover",sage,.562,.118,1.105,1.147)
        round("Crown",olive,.654,.085,.888,.935)
        round("Crown cap",sage,.707,.047,.623,.668)
        round("Helmet band",reed,.375,.078,1.224,1.296)
        for i=0,9 do
            local angle=i*pi/5
            local x,z=.581*math.sin(angle),.596*math.cos(angle)
            local col=i%3==0 and reed or (i%2==0 and sage or olive)
            pad("Cover seam",col,x,.483,z,.207,.145,.076,A(0,angle,0))
            if i%2==1 then
                pad("Cover tab",reed,x*.894,.563,z*.9,.12,.099,.075,A(0,angle,0))
            end
        end
        for _,q in ipairs(sides) do
            pad("Rail",sand,q*.571,.413,.006,.094,.092,.567,A(.06,0,0))
            pad("Suspension",web,q*.535,.251,.061,.092,.29,.118,A(.16,0,0))
            pad("Ear seal",graphite,q*.498,.004,.064,.209,.436,.43,nil,Enum.PartType.Cylinder)
            pad("Ear cup",tape,q*.589,.024,.059,.12,.343,.337,nil,Enum.PartType.Cylinder)
            pad("Headset inset",web,q*.654,.035,.057,.024,.174,.179,nil,Enum.PartType.Cylinder)
            pad("Strap",trim,q*.477,.083,-.225,.083,.162,.473,A(-.11,0,0))
            -- Split curved goggles with separate rubber, smoked lens and reflected sky.
            local yaw=A(0,-q*.265,-q*.055)
            pad("Goggle frame",black,q*.242,.084,-.472,.505,.296,.161,yaw)
            local lens=pad("Polarized lens",rgb(27,39,42),q*.26,.088,-.556,.424,.203,.04,yaw)
            lens.Reflectance=.16
            pad("Sky reflection",rgb(68,86,88),q*.267,.147,-.58,.351,.042,.022,yaw)
            pad("Lens shade",rgb(30,65,84),q*.266,.021,-.576,.348,.039,.022,yaw)
        end
        pad("Bridge",graphite,0,.086,-.584,.10,.118,.053)
        pad("Bracket",trim,0,.45,-.627,.292,.262,.111,A(-.14,0,0))
        pad("Mount",tape,0,.467,-.679,.211,.219,.06,A(-.14,0,0))
        pad("Socket",graphite,0,.493,-.713,.117,.086,.041)
        -- Rail hardware, retention loops and folded twin optic housing.
        for _,q in ipairs(sides) do
            local x=q*.121
            pad("Hinge",graphite,x,.571,-.73,.143,.097,.113)
            pad("Folded tube",trim,x,.686,-.72,.218,.221,.243,A(.28,pi/2,0),Enum.PartType.Cylinder)
            pad("Eyepiece",black,x,.714,-.828,.051,.172,.181,A(.28,pi/2,0),Enum.PartType.Cylinder)
            local iris=pad("Coated optic",rgb(50,103,97),x,.721,-.854,.026,.13,.134,A(.28,pi/2,0),Enum.PartType.Cylinder)
            iris.Reflectance=.31
            pad("Optic glint",rgb(177,219,207),x-.024,.747,-.87,.036,.035,.02)
            rod(group,"Goggle leash",web,V(q*.206*w,.43*h,-.64*d),V(q*.512*w,.354*h,-.341*d),.026,.028)
            for i=-1,1 do
                pad("Fastener",graphite,q*.626,.406+.012*i,.17*i,.029,.047,.045,nil,Enum.PartType.Cylinder)
            end
        end
        pad("Helmet tabs",tape,0,.405,.641,.405,.115,.049)
        rod(group,"Mic arm",trim,V(-.67*w,-.037*h,-.09*d),V(-.34*w,-.249*h,-.606*d),.035*h,.035*h)
        pad("Mic",graphite,-.268,-.249,-.606,.181,.101,.099)
    elseif kind=="chest" then
        pad("Tunic",olive,0,0,0,.978,.99,.976)
        pad("Collar",reed,0,.434,0,.643,.15,1.043)
        pad("Carrier lining",web,0,-.006,-.049,.896,.794,1.129)
        pad("Plate carrier",tape,0,-.007,-.157,.849,.755,1.033)
        pad("Bib",earth,0,.175,-.671,.517,.312,.058)
        pad("Webbing",sand,0,.058,-.712,.779,.048,.045)
        for i=-3,3 do
            for j=0,2 do
                pad("MOLLE",j==1 and web or trim,i*.099,.018+j*.064,-.72,.079,.04,.021)
            end
        end
        pad("Radio",graphite,-.46,.05,.48,.117,.4,.29)
        pad("Aerial",black,-.46,.36,.48,.019,.36,.036,A(0,0,.06))
        pad("PTT",graphite,-.31,.276,-.702,.112,.12,.064)
        pad("Talk",trim,-.31,.276,-.746,.066,.059,.046)
        pad("Pack",reed,0,.014,.642,.753,.805,.391)
        pad("Pack gusset",olive,0,.021,.822,.675,.706,.16)
        pad("Pack lid",sage,0,.225,.915,.677,.236,.09)
        pad("Patch border",web,0,.221,.969,.218,.204,.039)
        pad("Shield",rgb(31,68,95),0,.221,.989,.187,.178,.025)
        pad("Trident",sand,0,.221,1.007,.014,.134,.021)
        for _,q in ipairs(sides) do
            pad("Trident",sand,.052*q,.232,1.007,.014,.092,.021,A(0,0,-q*.135))
            pad("Trident",sand,.023*q,.175,1.007,.061,.014,.021,A(0,0,q*.517))
            pad("Trident",sand,.026*q,.209,1.007,.049,.012,.021,A(0,0,-q*.483))
        end
        pad("Back pocket",olive,0,-.126,.942,.57,.289,.125)
        pad("Zip",trim,0,-.048,1.008,.54,.028,.022)
        for _,q in ipairs(sides) do
            pad("Yoke",web,q*.322,.308,-.03,.162,.401,1.35)
            pad("Strap",sand,q*.321,.348,-.702,.121,.314,.078,A(0,0,q*.064))
            pad("Buckle",trim,q*.32,.234,-.748,.113,.113,.049)
            pad("Slide",tape,q*.32,.241,-.776,.064,.039,.02)
            pad("Pack strap",web,q*.206,.182,.968,.067,.51,.047)
            pad("Compression clip",trim,q*.206,.153,1.001,.088,.088,.039)
            pad("Pocket",earth,q*.395,-.14,.656,.137,.407,.275)
        end
        for i=-1,1 do
            local x=i*.248
            pad("Pouch gusset",web,x,-.177,-.766,.232,.321,.222)
            pad("Pouch",i==0 and olive or tape,x,-.198,-.842,.215,.255,.155)
            pad("Flap",i==0 and sage or sand,x,-.105,-.898,.229,.114,.089)
            pad("Tab",web,x,-.182,-.939,.052,.118,.034)
            pad("Snap",trim,x,-.201,-.963,.035,.033,.022)
        end
        -- Stitched plate pockets, webbing, hydration hose, shoulder PTT and carabiner.
        for _,q in ipairs(sides) do
            for i=0,3 do
                pad("MOLLE loop",web,q*.301,.112-i*.066,-.694,.135,.032,.043)
                pad("MOLLE stitch",sand,q*.286,.112-i*.066,-.722,.013,.036,.02)
            end
            pad("Pack side seam",web,q*.313,.018,.917,.028,.59,.056)
            pad("Zip pull",sand,q*.203,-.097,1.025,.032,.103,.036,A(0,0,q*.18))
            pad("Shoulder edge",reed,q*.409,.39,.002,.087,.135,1.088,A(0,0,-q*.23))
            for i=0,2 do
                pad("Pack webbing",tape,q*.15,-.253+.068*i,1.009,.204,.03,.021)
            end
        end
        local points={V(.31*w,.16*h,.96*d),V(.31*w,.49*h,.56*d),V(.299*w,.507*h,-.42*d),
            V(.249*w,.372*h,-.78*d),V(.214*w,.179*h,-.833*d)}
        for i=1,#points-1 do rod(group,"Hydration tube",reed,points[i],points[i+1],.061,.061) end
        pad("Bite valve",graphite,.214,.171,-.833,.048,.083,.086)
        pad("PTT",trim,-.265,.27,-.78,.116,.16,.073,A(0,0,.09))
        pad("PTT key",black,-.265,.275,-.829,.08,.105,.032)
        for i=1,3 do pad("PTT grille",sage,-.265,.235+i*.023,-.853,.057,.009,.019) end
        rod(group,"Comms cable",graphite,V(-.277*w,.202*h,-.839*d),V(-.403*w,.174*h,-.766*d),.029,.029)
        flag(.009,.203,-.731,.338,.153)
        pad("Radio",trim,-.427,.053,-.688,.113,.317,.231)
        pad("Antenna",graphite,-.44,.318,-.678,.019,.296,.038,A(0,0,.055))
        for i=0,2 do pad("Speaker",sage,-.427,.133-i*.042,-.814,.071,.016,.026) end
        if limb.Name=="Torso" then
            pad("Belt",web,0,-.434,0,1.01,.108,1.104)
            pad("Belt clasp",graphite,0,-.432,-.57,.184,.076,.083)
            pad("Release",sand,0,-.432,-.624,.068,.035,.03)
        end
    elseif kind=="belt" then
        pad("Tunic hem",reed,0,0,0,1,1,1)
        pad("Belt",web,0,.09,0,1.029,.56,1.121)
        pad("Belt clasp",graphite,0,.09,-.575,.21,.442,.122)
        pad("Release",sand,0,.09,-.646,.093,.21,.035)
        for _,q in ipairs(sides) do pad("Belt loop",tape,q*.31,.09,-.55,.082,.64,.082) end
    else
        local arm=kind=="arm" or kind=="sleeve" or kind=="forearm"
        local long=kind=="arm" or kind=="leg"
        if kind~="boot" and kind~="glove" then
            local scale=long and .802 or 1
            local middle=long and .1 or 0
            pad("Fatigues",olive,0,middle,0,.963,scale,.963)
            -- Large staggered steps span the front, back and outside of each limb.
            local seed=(arm and 0 or 2)+(sign==1 and 1 or 0)
            local tones={reed,sage,earth,reed,sage,reed}
            for i=0,(long and 5 or 2) do
                local y=middle+scale*(.41-i*(long and .149 or .302))
                local j=(seed+3*i+math.floor(i/2))%6
                local x=({-.248,.091,.224,-.09,.301,-.211})[j+1]
                local c=tones[(i+seed)%6+1]
                local sy=scale*(long and .102 or .179)
                local sx=.27+((j*2)%5)*.045
                local step=x>0 and -.135 or .135
                pad("Camo",c,x,y,-.485,sx,sy,.022)
                pad("Camo step",c,x+step,y-sy*.73,-.485,.191,sy*.48,.022)
                pad("Camo",c,-x,y,.485,sx,sy*.96,.022)
                pad("Camo step",c,-x-step,y-sy*.75,.485,.221,sy*.56,.022)
                pad("Camo",tones[j+1],.485*sign,y,x,.022,sy,sx)
                if i%2==0 then
                    pad("Camo step",tones[j+1],.485*sign,y-sy*.775,x+step,.022,sy*.57,.198)
                end
            end
        end
        if kind=="arm" or kind=="sleeve" then
            local y=long and .291 or .092
            local band=long and .063 or .119
            pad("Sleeve pocket",reed,.496*sign,y,0,.088,band*4.86,.707)
            pad("Pocket flap",sage,.542*sign,y+band*1.57,0,.056,band*1.19,.695)
            pad("Insignia",trim,.552*sign,y-band*.376,0,.056,band*2.52,.553)
            pad("UA blue",rgb(32,109,203),.589*sign,y+.124*band,0,.024,band,.478)
            pad("UA yellow",gold,.589*sign,y-.876*band,0,.024,band,.478)
            pad("Pocket zipper",trim,.566*sign,y+band*1.04,0,.031,band*.26,.626)
            pad("Zipper pull",sand,.585*sign,y+band*.69,.231,.036,band*.81,.066)
            pad("Sleeve seam",reed,0,y-band*2.68,0,.996,.64*band,.996)
        end
        if kind=="arm" or kind=="forearm" then
            local y=long and -.125 or -.055
            local sy=long and .125 or .263
            for i=0,9 do
                local sw={reed,web,sage,earth}
                local x=((i*7)%11-5)*.069
                local v=((i*3)%10-4.5)*.083
                pad("Ripstop",sw[i%4+1],x,v,-.502,.171+i%3*.045,.069,.021,A(0,0,.21*math.sin(i)))
            end
            pad("Elbow patch",reed,0,y,.49,.79,sy*1.54,.063)
            pad("Elbow guard",tape,0,y,.539,.613,sy*1.21,.06)
            if sign<0 then
                pad("Watch strap",trim,0,y-sy*.86,0,1.012,sy*.48,1.009)
                pad("Watch",black,-.536,y-sy*.86,0,.109,.301*w/h,.299,nil,Enum.PartType.Cylinder)
                pad("Dial",rgb(67,93,87),-.602,y-sy*.86,0,.037,.227*w/h,.221,nil,Enum.PartType.Cylinder)
                pad("Hands",ink,-.629,y-sy*.82,0,.023,.019,.132,A(.58,0,0))
            end
        end
        if kind=="leg" or kind=="thigh" then
            local y=long and .282 or .045
            local sy=long and .243 or .468
            pad("Cargo pocket",reed,.496*sign,y,0,.139,sy,.696)
            pad("Cargo flap",sage,.564*sign,y+sy*.31,0,.069,sy*.36,.705)
            pad("Pocket tab",web,.598*sign,y+sy*.046,0,.044,sy*.336,.111)
        end
        if kind=="leg" or kind=="shin" then
            local y=long and -.045 or .199
            local sy=long and .244 or .452
            pad("Knee strap",web,0,y,0,1.012,sy*.49,1.014)
            for _,q in ipairs(sides) do
                pad("Shell anchor",graphite,q*.327,y,-.607,.068,sy*.62,.07)
                pad("Snap",sand,q*.326,y,-.654,.045,sy*.104,.027)
            end
            pad("Knee cuff",trim,0,y,-.522,.76,sy*1.14,.16)
            pad("Knee shell",tape,0,y,-.597,.612,sy*.915,.105)
            for i=-1,1 do pad("Knee rib",web,0,y+sy*i*.211,-.653,.433,.076*sy,.026) end
        end
        if kind=="arm" or kind=="glove" then
            local y=long and -.392 or 0
            local sy=long and .207 or 1
            pad("Glove",trim,0,y,0,.912,sy,.924)
            pad("Wrist",web,0,y+.391*sy,0,.962,.31*sy,.992)
            pad("Hand guard",leather,.462*sign,y-.078*sy,0,.096,.525*sy,.708)
            for i=-1,2 do
                pad("Knuckle",leather,.461*sign,y-.233*sy,i*.166-.081,.13,.256*sy,.146)
            end
            pad("Thumb",web,-.314*sign,y+.032*sy,-.417,.256,.596*sy,.255)
        elseif kind=="leg" or kind=="boot" then
            local y=long and -.397 or 0
            local sy=long and .211 or 1
            pad("Boot",leather,0,y,-.034,.962,sy,1.071)
            pad("Toe cap",web,0,y-.121*sy,-.54,.959,.671*sy,.335)
            pad("Tread",sole,0,y-.404*sy,-.109,.995,.217*sy,1.25)
            pad("Boot cuff",earth,0,y+.43*sy,.036,.99,.28*sy,1.004)
            for _,q in ipairs(sides) do
                pad("Lace",sand,0,y+.282*sy,-.582,.501,sy*.065,.042,A(0,0,q*.153))
            end
        end
    end
    group.WorldPivot=CFrame.identity
    return group
end
-- Local presentation preference. Remember only marked pieces, including
-- preview models and other players' uniforms. Never edit avatar clothes.
local plain=false
local marks=setmetatable and setmetatable({},{__mode="k"}) or {}
local function livery(model,kind)
    local paint={Drum=true,["Yellow drum end"]=true,Inner=true,["Wing band"]=true,
        ["Wing tip"]=true,["Blade tip"]=true,Paint=true,Edge=true}
    local hide={Trident=true,Letter=true,Blue=true,Yellow=true,Cobalt=true,Band=true}
    for _,p in ipairs(model:GetDescendants()) do
        if p:IsA("BasePart") then
            local name=p.Name
            if name:sub(1,3)=="UA " or (hide[name] and (kind==1 or not kind)) then
                marks[p]={alpha=p.LocalTransparencyModifier or 0}
                if plain then p.LocalTransparencyModifier=1 end
            elseif paint[name] and (kind==2 or kind==4) then
                marks[p]={color=p.Color}
                if plain then p.Color=steel end
            end
        end
    end
end
local function toggleMarks()
    plain=not plain
    for p,m in pairs(marks) do
        if not p.Parent then marks[p]=nil
        elseif m.color then
            if p.Color==(plain and m.color or steel) then p.Color=plain and steel or m.color end
        else p.LocalTransparencyModifier=plain and 1 or m.alpha end
    end
end

local function costume()
    local folder,owner,segments
    local function remove()
        if folder then folder:Destroy() end
        folder,owner,segments=nil,nil,nil
    end
    local function follow(char)
        if owner~=char then
            remove()
            owner,segments=char,{}
            folder=make("Folder",nil,{Name="TCK_LocalUniform"})
        end
        local head=char:FindFirstChild("Head")
        local camera=workspace.CurrentCamera
        if camera and head and (camera.CFrame.Position-head.Position).Magnitude<1.1 then
            folder.Parent=nil
            return
        end
        for name,kind in pairs(uniformParts) do
            local limb=char:FindFirstChild(name)
            local seg=segments[name]
            if seg and (seg.limb~=limb or seg.size~=limb.Size) then
                seg.group:Destroy()
                segments[name],seg=nil,nil
            end
            if limb and limb:IsA("BasePart") then
                if not seg then
                    seg={limb=limb,size=limb.Size,group=dressPart(folder,limb,kind)}
                    livery(seg.group)
                    segments[name]=seg
                end
                if seg.last~=limb.CFrame then
                    seg.last=limb.CFrame
                    seg.group:PivotTo(seg.last)
                end
            end
        end
        if folder.Parent~=workspace then folder.Parent=workspace end
    end
    return follow,remove
end


local function dispose(rig)
    if not rig then return end
    if rig.pilot and not rig.pilot.Parent then rig.pilot:Destroy() end
    if rig.arms and not rig.arms.Parent then rig.arms:Destroy() end
    rig.root:Destroy()
end
local function newRig(kind,striped,scale,preview)
    local folder=Instance.new("Folder")
    folder.Name=preview and "Showroom" or (kind==1 and "TCK_LocalVan" or kind==2 and "TCK_Biplane" or kind==4 and "TCK_Quad" or "TCK_Geran")
    local ok,rig=pcall(function()
        if kind==4 then return quad(folder) end
        if kind==3 then return geran(folder) end
        if kind==2 then return biplane(folder,scale,preview) end
        return (geometry and buildGLB or buildOffline)(folder,striped,scale,preview)
    end)
    if not ok then
        folder:Destroy()
        error(rig)
    end
    if not preview and kind<3 then pcall(accents,rig) end
    livery(folder,kind)
    rig.id=math.random(1,1000000000)
    rig.kind,rig.angle,rig.radius=kind,.334,rig.radius or .94
    return rig
end

local function planePose(rig,frame,pitch,roll)
    local pivot=1.65*rig.scale
    local body=frame*CF(0,pivot,0)*A(pitch,0,roll)*CF(0,-pivot,0)
    if not rig.lastBody or (rig.lastBody.Position-body.Position).Magnitude>.0003
        or (rig.lastBody.LookVector-body.LookVector).Magnitude>.0003
        or (rig.lastBody.UpVector-body.UpVector).Magnitude>.0003 then
        rig.body:PivotTo(body)
        rig.pilot:PivotTo(body)
        rig.lastBody=body
    end
    rig.prop:PivotTo(body*rig.at*A(0,0,rig.angle))
end
local function parkModel(rig)
    if rig.kind==2 then
        rig.pilot.Parent=nil
        vortices(rig,false)
        illuminate(rig,false,false,false)
        planePose(rig,rig.base,0,0)
    else
        wheelPose(rig,rig.base,rig.spin or 0,0,0,0)
        illuminate(rig,false,false,false)
    end
    rig.root.Parent=workspace
end

local function remotePanel(api,input,tr,parent,command)
    local ui={held={},bars={},noise={},tears={}}
    local function frame(parent,name,x,y,w,h,c,alpha)
        return make("Frame",parent,{Name=name,Position=UDim2.fromScale(x,y),Size=UDim2.fromOffset(w,h),
            BackgroundColor3=c,BackgroundTransparency=alpha or 0,BorderSizePixel=0})
    end
    local function rounded(o,r)
        make("UICorner",o,{CornerRadius=UDim.new(0,r)})
        return o
    end
    local function center(o,dx,dy)
        o.AnchorPoint=Vector2.new(.5,.5)
        o.Position=o.Position+UDim2.fromOffset(dx or 0,dy or 0)
        return o
    end
    local function label(parent,text,x,y,w,h,size,color,font)
        return center(make("TextLabel",parent,{Position=UDim2.fromScale(x,y),Size=UDim2.fromOffset(w,h),
            BackgroundTransparency=1,Font=font or Enum.Font.Code,TextSize=size,Text=text,TextColor3=color or ink,
            TextStrokeColor3=black,TextStrokeTransparency=.52}))
    end
    local function button(parent,key,text,x,y,w,h,dx,dy)
        local b=rounded(center(make("TextButton",parent,{Name=key,Text=text,TextColor3=ink,TextSize=13,
            Font=Enum.Font.GothamBold,BorderSizePixel=0,BackgroundColor3=rgb(38,57,72),
            Position=UDim2.fromScale(x,y),Size=UDim2.fromOffset(w,h)}),dx,dy),8)
        api:Connect(b.Activated,function() command(key) end)
        return b
    end
    local card=rounded(center(frame(parent,"Console",.5,.5,318,228,navy,.025)),14)
    card.Visible=false
    ui.card=card
    ui.cardScale=make("UIScale",card,{Scale=1})
    make("UIStroke",card,{Color=mint,Transparency=.48,Thickness=1})
    ui.title=label(card,tr("ГЕРАНЬ   /   ПУЛЬТ","GERAN   /   CONSOLE"),.5,.115,230,25,17,mint,Enum.Font.GothamBold)
    button(card,"close","×",1,0,29,29,-23,23)
    ui.note=label(card,"",.5,.27,297,24,14,ink,Enum.Font.GothamMedium)
    label(card,input.KeyboardEnabled and tr("Мышь  курс     W S  скорость\nQ  горизонт    ПКМ  курсор    C  вид",
        "Mouse  steer     W S  speed\nQ  level    RMB  cursor    C  view") or
        tr("Управление на экране","Use the on-screen controls"),.5,.45,300,49,14,muted)
    ui.launch=button(card,"launch","",.5,.7,282,43)
    ui.launch.BackgroundColor3=mint
    ui.launch.TextColor3=navy
    button(card,"remove",tr("Убрать установку","Remove launcher"),.5,.895,282,30)

    local hud=frame(parent,"Downlink",0,0,0,0,navy,1)
    hud.Size=UDim2.fromScale(1,1)
    hud.Visible=false
    ui.hud=hud
    -- Scale fixed-size instruments on narrow devices without shrinking the feed.
    ui.hudScale=make("UIScale",hud,{Scale=1})
    local fx=frame(hud,"Signal",0,0,0,0,rgb(37,76,80),.95)
    fx.Size=UDim2.fromScale(1,1)
    fx.ClipsDescendants=true
    ui.fx=fx
    ui.tracking=frame(fx,"Sync",0,0,0,16,ink,.96)
    ui.tracking.Size=UDim2.new(1,0,0,16)
    make("UIGradient",ui.tracking,{Rotation=90,Color=ColorSequence.new(navy,ink)})
    for i=1,48 do
        local scan=frame(fx,"Line",0,(i-1)/48,0,1,black,.87)
        scan.Size=UDim2.new(1,0,0,1)
    end
    for i=1,5 do
        local strip=frame(fx,"Sync tear",0,0,0,0,i%2==0 and black or mint,1)
        local edge=frame(strip,"Chroma",0,1,0,2,i%2==0 and rgb(212,110,109) or ink,1)
        edge.Size=UDim2.new(1,0,0,2)
        ui.tears[i]={strip,edge}
    end
    for i=1,54 do
        ui.noise[i]=frame(fx,"Static",0,0,0,1,i%3==0 and black or ink,1)
    end
    local strip=rounded(center(frame(hud,"Telemetry",.5,0,310,55,navy,.22),0,36),9)
    ui.source=label(strip,"",.175,.29,107,21,15,mint)
    ui.time=label(strip,"",.5,.29,101,21,16)
    ui.signal=label(strip,"",.782,.29,72,21,14)
    for i=1,4 do
        ui.bars[i]=center(frame(strip,"Level",.895,.33,4,4+i*3,mint),6*i,-i*1.5)
    end
    ui.stats=label(strip,"",.5,.744,308,22,15)
    local horizon=center(frame(hud,"Horizon",.5,.5,0,0,ink,1))
    ui.horizon=horizon
    for j=-2,2 do
        for _,q in ipairs(sides) do
            center(frame(horizon,"Scale",0,0,j==0 and 38 or 17,j==0 and 2 or 1,
                j==0 and mint or ink,j==0 and .12 or .43),q*58,j*22)
        end
    end
    for _,q in ipairs(sides) do
        center(frame(hud,"Cross",.5,.5,13,2,ink),q*13,0)
        center(frame(hud,"Cross",.5,.5,2,13,ink),0,q*13)
        for _,k in ipairs(sides) do
            center(frame(hud,"Bracket",.5,.5,15,2,mint,.29),q*103,k*65)
            center(frame(hud,"Bracket",.5,.5,2,14,mint,.29),q*110,k*59)
        end
    end
    center(frame(hud,"Dot",.5,.5,3,3,mint))
    ui.mode=label(hud,"",.5,.5,258,23,16,mint)
    center(ui.mode,0,85)
    local keys=rounded(center(frame(hud,"Controls",.5,1,304,42,navy,.24),0,-34),10)
    button(keys,"view",tr("C  Вид","C  View"),.17,.5,91,32)
    ui.filter=button(keys,"filter","",.5,.5,93,32)
    button(keys,"abort",tr("X  Выход","X  Exit"),.83,.5,91,32).BackgroundColor3=rgb(111,51,46)
    if input.KeyboardEnabled then
        local tip=label(hud,tr("Мышь  курс    Q  горизонт    W S  скорость    ПКМ  курсор",
            "Mouse  steer    Q  level    W S  speed    RMB  cursor"),.5,1,0,27,14)
        tip.Size=UDim2.new(1,-15,0,27)
        tip.TextWrapped=true
        center(tip,0,-78)
        tip.Visible=not input.TouchEnabled
    end
    if input.TouchEnabled then
        ui.level=button(hud,"level","Q",1,1,51,43,-40,-207)
        local pad=frame(hud,"Look",.23,.20,0,0,black,1)
        pad.Size=UDim2.fromScale(.54,.46)
        pad.Active=true
        api:Connect(pad.InputBegan,function(k)
            if ui.quad and not ui.touch and k.UserInputType==Enum.UserInputType.Touch then
                ui.touch,ui.lastPos=k,k.Position
            end
        end)
        api:Connect(input.InputChanged,function(k)
            if k==ui.touch then
                local delta=k.Position-ui.lastPos
                ui.lastPos=k.Position
                ui.dx=(ui.dx or 0)+delta.X
                ui.dy=(ui.dy or 0)+delta.Y
            end
        end)
        for _,entry in ipairs({{"left","←",0,34,94},{"right","→",0,91,94},
            {"fast","+",0,34,151},{"slow","−",0,91,151},{"up","↑",1,-40,151},{"down","↓",1,-40,94}}) do
            local key=entry[1]
            local b=rounded(center(make("TextButton",hud,{Name=key,Text=entry[2],Font=Enum.Font.GothamBold,
                TextSize=23,TextColor3=ink,BackgroundColor3=navy,BackgroundTransparency=.18,
                Position=UDim2.fromScale(entry[3],1),Size=UDim2.fromOffset(51,50)}),entry[4],-entry[5]),14)
            api:Connect(b.InputBegan,function(k)
                if k.UserInputType==Enum.UserInputType.Touch then ui.held[key]=k end
            end)
        end
        api:Connect(input.InputEnded,function(k)
            if k==ui.touch then ui.touch=nil end
            for key,held in pairs(ui.held) do if held==k then ui.held[key]=nil end end
        end)
    end
    ui.replay=label(parent,tr("ВНЕШНЯЯ КАМЕРА","EXTERNAL VIEW"),.5,1,280,32,15,ink)
    center(ui.replay,0,-44)
    ui.replay.Visible=false
    return ui
end

local function fitPanel(ui,cam)
    if not cam then return end
    local screen=cam.ViewportSize
    if screen.X<=1 or screen.Y<=1 or screen==ui.screen then return end
    ui.screen=screen
    ui.cardScale.Scale=clamp(math.min((screen.X-18)/318,(screen.Y-46)/228),.55,1)
    local scale=clamp(math.min((screen.X-14)/310,(screen.Y-52)/390),.56,1)
    ui.hudScale.Scale=scale
    ui.hud.Size=UDim2.fromScale(1/scale,1/scale)
end

local function telemetry(ui,f,tr,filter)
    fitPanel(ui,f.cam)
    local t=f.t
    local glitch=t<f.glitchUntil
    local weak=1-f.signal
    local noise=clamp(.025+weak^1.6*.94+(glitch and .38 or 0),0,1)
    ui.quad=f.quad
    ui.fx.Visible=filter and not f.chase
    ui.tracking.Position=UDim2.fromScale(0,((t*.21+f.drift)%1.12)-.12)
    ui.tracking.BackgroundTransparency=.99-noise*.33
    ui.tracking.Size=UDim2.new(1,0,0,12+noise*41)
    if ui.fx.Visible and t>=(f.refresh or 0) then
        f.refresh=t+1/30
        ui.fx.BackgroundTransparency=1-noise*(glitch and .42 or .14)
        local line=(f.drift+t*.7)%1
        for i,p in ipairs(ui.noise) do
            p.Visible=math.random()<.08+noise
            local y=i%3==0 and (line+math.random()*.092)%1 or math.random()
            p.Position=UDim2.fromScale(math.random()*1.08-.08,y)
            p.Size=UDim2.new(.008+math.random()^2*(.22+noise*.49),0,0,i%8==0 and 1+noise*5 or 1)
            p.BackgroundTransparency=1-(.06+.73*noise)*math.random()
        end
        for i,band in ipairs(ui.tears) do
            local p,edge=band[1],band[2]
            p.Visible=glitch or math.random()<noise^2*.53
            p.Position=UDim2.fromScale(-.2+math.random()*.36,(line+i*.024+math.random()*.023)%1)
            p.Size=UDim2.new(.64+math.random()*.64,0,0,3+math.random()*noise*27)
            p.BackgroundTransparency=.96-noise*math.random()*.28
            edge.BackgroundTransparency=.88-noise*.35
        end
    end
    ui.horizon.Rotation=math.deg(f.roll)*.6
    ui.horizon.Position=UDim2.new(.5,0,.5,math.deg(f.pitch)*.91)
    if t<f.nextHUD then return end
    f.nextHUD=t+.075
    ui.filter.Text=filter and tr("V  Эфир","V  Feed") or tr("V  Чисто","V  Clean")
    ui.source.Text=(f.quad and "04" or "03")..(f.chase and " / EXT" or " / FPV")
    ui.time.Text=string.format("%02d:%02d",math.floor(t/60),math.floor(t)%60)
    ui.signal.Text=string.format("%d%%",math.floor(f.signal*100+.5))
    for i,bar in ipairs(ui.bars) do
        bar.BackgroundColor3=i<=math.ceil(f.signal*4) and (f.signal<.32 and amber or mint) or steel
    end
    local heading=math.floor(-math.deg(f.yaw)+.5)%360
    local altitude=workspace:Raycast(f.pos,-UP*1500,f.ray)
    local alt=altitude and tostring(math.floor(altitude.Distance*.28+.5)) or "--"
    ui.stats.Text=string.format(tr("%03d км/ч   %03d°   %s м   %d м от ПУ","%03d km/h   %03d°   %s m   %d m out"),
        math.floor(f.speed*1.008+.5),heading,alt,math.floor(f.range*.28+.5))
    ui.mode.Text=t<.95 and tr("ВЗЛЁТ","LAUNCH") or
        (f.signal<.32 and tr("СЛАБЫЙ СИГНАЛ","WEAK SIGNAL") or (f.mouse and tr("МЫШЬ","MOUSE") or ""))
end


-- Native emitter profiles are available only in hosts exposing all three types.
local function particleBurst(source)
    local function puff(name,tex,col,alpha,sz,speed,life,accel,drag,emission,count)
        local e=make("ParticleEmitter",source,{Name=name,Texture="rbxasset://textures/particles/"..tex..".dds",
            Enabled=false,Rate=0,LightEmission=emission,LightInfluence=0,Color=col,
            Transparency=alpha,Size=sz,Speed=speed,Lifetime=life,Acceleration=accel,Drag=drag,
            Rotation=NumberRange.new(-180,180),RotSpeed=NumberRange.new(-80,80),
            SpreadAngle=Vector2.new(180,180)})
        e:Emit(count)
    end
    local function curve(a,b,c,k)
        return NumberSequence.new({NumberSequenceKeypoint.new(0,a),NumberSequenceKeypoint.new(k,b),
            NumberSequenceKeypoint.new(1,c)})
    end
    puff("Flame","fire_main",ColorSequence.new(rgb(255,246,168),rgb(235,68,18)),
        curve(.16,.09,1,.28),curve(1,6.8,3,.44),NumberRange.new(8,28),
        NumberRange.new(.32,.68),UP*15,4,1,35)
    puff("Plume","smoke_main",ColorSequence.new(rgb(43,39,36),rgb(100,96,93)),
        curve(1,.17,1,.23),curve(2,7,12,.48),NumberRange.new(6,23),
        NumberRange.new(1.3,2.1),UP*12,3,0,31)
    puff("Dust","smoke_main",ColorSequence.new(rgb(162,146,120),rgb(92,88,84)),
        curve(.88,.61,1,.28),NumberSequence.new(1.5,6),NumberRange.new(14,32),
        NumberRange.new(.7,1.3),-UP*9,3,.08,16)
    puff("Embers","sparkles_main",ColorSequence.new(bulb,amber),NumberSequence.new(.01,1),
        NumberSequence.new(.65,.04),NumberRange.new(22,52),NumberRange.new(.5,1.35),-UP*48,1.2,1,68)
end

-- AXAHUB API 9: use world-sized smoke and fire sprites with the same textures.
-- Their positions, sizes and fades follow the replay clock, including on slow frames.
local function localBurst(f,source)
    f.puffs={}
    local n=f.normal
    local u=n:Cross(abs(n.Y)<.92 and UP or V(1,0,0)).Unit
    local v=n:Cross(u)
    local function layer(name,origin,count,radius,size,rise,life,delay)
        local flame=name=="Flame" or name=="Burn"
        local dust=name=="Dust"
        for i=1,count do
            local angle=i*2.39996+math.random()*.38
            local spread=radius*(.54+.46*math.random())
            local drift=(u*math.cos(angle)+v*math.sin(angle))*spread
            if name=="Burn" then
                drift=V(math.cos(angle)*spread,0,math.sin(angle)*spread)
            else
                drift=drift+n*(dust and .3 or .5+radius*math.random()*.68)
            end
            local gui=make("BillboardGui",source,{Name=name,Size=UDim2.fromScale(1,1),
                LightInfluence=0,AlwaysOnTop=false})
            local image=make("ImageLabel",gui,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,
                Image="rbxasset://textures/particles/"..(flame and "fire_main" or "smoke_main")..".dds",
                ImageTransparency=1})
            local start=delay+math.random()*(name=="Burn" and 1.65 or name=="Plume" and .20 or .047)
            table.insert(f.puffs,{gui=gui,image=image,origin=origin-f.impact,drift=drift,
                lift=rise*(.54+math.random()*.61),rot=math.deg(angle)%360,spin=math.random(-85,85),
                start=start,duration=life*(.76+math.random()*.24),size=size*(.72+math.random()*.28),
                flame=flame,dust=dust,shade=math.random(0,22)})
        end
    end
    if not (NumberSequence and NumberSequenceKeypoint and NumberRange and pcall(particleBurst,source)) then
        layer("Dust",f.impact,13,9.3,5.8,1.3,1.33,0)
        layer("Plume",f.impact,13,4.6,9,8.5,2.02,.04)
        layer("Flame",f.impact,11,3.8,7.3,3.1,.71,0)
    end
    if f.wreck then
        local base,s=f.wreck.base,f.wreck.scale
        local hood=(base*(f.wreck.kind==1 and CF(0,3.18*s,-4.58*s) or CF(0,1.64*s,-2*s))).Position
        layer("Flame",f.center,9,5.8,10,5.4,.91,.16)
        layer("Plume",f.center+UP*(2*s),9,5.5,12,11,2.64,.18)
        layer("Burn",hood,13,2.9,5.6,4,.93,.29)
        layer("Plume",hood,7,2.6,8,9,1.83,.78)
        local engine=piece(f.fx,"Engine fire",amber,CF(hood),V(.2,.2,.2),neon)
        engine.Transparency=1
        f.engineLight=make("PointLight",engine,{Brightness=0,Range=23,Color=rgb(255,131,39),Shadows=false})
    end
end
local function animateBurst(f,age)
    for i=#f.puffs,1,-1 do
        local p=f.puffs[i]
        local t=(age-p.start)/p.duration
        if t>=1 then
            p.gui:Destroy()
            table.remove(f.puffs,i)
        elseif t>=0 then
            local spread=1-math.exp(-5*t)
            local d=p.size*(.18+.59*spread+.36*t)
            local opacity=math.min(1,t*(p.flame and 12 or 5))*(1-t*t)
            local lift=UP*(p.lift*t*(.6+.4*t))
            local offset=p.origin+p.drift*spread+lift+V(1.8,0,.49)*(t*t)
            local shade=p.shade
            if p.flame then
                d=d*(1-.46*t*t)
                p.image.ImageColor3=rgb(255-88*t*t,238-193*t,math.max(12,158-218*t))
            elseif p.dust then
                opacity=opacity*.54
                p.image.ImageColor3=rgb(156+shade,134+shade,113+shade)
            else
                local c=35+shade+56*t
                p.image.ImageColor3=rgb(c+24*(1-t)^4,c-3,c-7)
                opacity=opacity*.86
            end
            p.gui.Size=UDim2.fromScale(d,d)
            p.gui.StudsOffsetWorldSpace=offset
            p.image.Rotation=p.rot+p.spin*t
            p.image.ImageTransparency=1-opacity
        end
    end
end

-- Keep all debris anchored, non-queryable and inside the replay folder.
local function scatter(f,part,frame,v,spin,life,radius,delay,wheel)
    f.shards[#f.shards+1]={part=part,at=frame.Position,rot=frame.Rotation,v=v,spin=spin,
        life=life,r=radius,delay=delay or 0,wheel=wheel}
end
local function wreckVan(f)
    local van=f.wreck
    local s,base=van.scale,van.base
    illuminate(van,false,false,false)
    local torn={Bonnet=true,["Rear door"]=true,["Front bumper"]=true,["Mirror case"]=true,
        ["Rear bumper"]=true,["Upper grille"]=true}
    local glassParts={Windscreen=true,["Side glass"]=true,["Quarter glass"]=true,Mirror=true}
    local nearSide=(f.impact-base.Position):Dot(base.RightVector)>=0 and 1 or -1
    for _,p in ipairs(van.body:GetDescendants()) do
        if p:IsA("BasePart") then
            local hot=(p.Position-f.impact).Magnitude<4.2*s
            p.Reflectance=0
            p.Material=metal
            local at=base:ToObjectSpace(p.CFrame)
            local pos=at.Position/s
            local side=pos.X*nearSide>0
            local d=(p.Position-f.impact).Magnitude/s
            local crush=clamp(1-d/5.6,0,1)
            p.Color=p.Color:Lerp(hot and rgb(33,27,23) or rgb(61,56,52),hot and .93 or .69)
            if p.Name=="Roof" or p.Name=="Roof cap" or p.Name=="Roof bevel" then
                p.CFrame=base*CF(0,-.25*s,0)*A(.025,0,-nearSide*.061)*at
            elseif p.Name=="Nose" or p.Name=="Cab" or p.Name=="Cargo" then
                p.Size=V(p.Size.X*(1-crush*.09),p.Size.Y*.94,p.Size.Z*(1-crush*.16))
            elseif crush>.02 and not torn[p.Name] then
                local dent=V(side and -nearSide*.66 or 0,-.41,pos.Z<0 and .7 or -.39)
                p.CFrame=base*CF(dent*(crush*s))*at*A(.18*crush,0,nearSide*.19*crush)
            end
            if glassParts[p.Name] then
                p.Transparency=1
            elseif torn[p.Name] then
                p.Parent=f.fx
                local out=p.Position-f.center
                local launch=out*1.41+UP*math.random(13,20)+f.frame.LookVector*4
                scatter(f,p,p.CFrame,launch,V(math.random(3,8),2,-4),2.72,.38,.16)
            end
        elseif p:IsA("SurfaceGui") then p.Enabled=false end
    end
    -- Drop the damaged side onto its suspension and throw one wheel clear.
    van.body:PivotTo(base*CF(0,-.27*s,0)*A(.025,0,-nearSide*.098))
    local nearest,dist
    for _,wheel in ipairs(van.wheels) do
        local d=((base*wheel.at).Position-f.impact).Magnitude
        if not dist or d<dist then nearest,dist=wheel,d end
    end
    if nearest then
        nearest.model.Parent=f.fx
        local at=base*nearest.at
        local v=base.RightVector*nearSide*9+base.LookVector*4+UP*14
        scatter(f,nearest.model,at,v,V(10,.9,.13),3,s*van.radius,.18,true)
    end
    for _,side in ipairs(sides) do
        for i=0,3 do
            local at=base*CF(side*2.42*s,(1.59+i*.146)*s,(1.67+i*.11)*s)*A(-.23,0,side*.14)
            piece(van.root,"Scorch",rgb(38,33,30),at,V(.046,.136,1.93-i*.29)*s,metal)
        end
    end
    for i=1,18 do
        local angle=i*2.4
        local at=CF(f.impact)
        local bit=piece(f.fx,"Glass",sky,at,V(.17,.032,.31),metal,"wedge")
        bit.Reflectance=.42
        local v=V(math.cos(angle),.32+math.random(),math.sin(angle))*math.random(9,17)
        scatter(f,bit,at,v+f.normal*7,V(7,12,8),1.3,.04)
    end
end

local function wreckPlane(f)
    local rig=f.wreck
    local s,base=rig.scale,rig.base
    rig.pilot.Parent=nil
    if rig.smoke then rig.smoke:Destroy() rig.smoke=nil end
    local floor=workspace:Raycast(base.Position+UP*.4,-UP*3000,f.ray)
    if floor and base.Position.Y-floor.Position.Y>.38 then
        local drop=base.Position.Y-floor.Position.Y
        if f.scene and f.fx and not f.instant then
            f.scene.falling=f.scene.falling or {}
            f.scene.falling[rig]={distance=drop,speed=0}
        else base=base+UP*(-drop) end
    end
    vortices(rig,false)
    illuminate(rig,false,false,false)
    local q=(f.impact-base.Position):Dot(base.RightVector)>=0 and 1 or -1
    -- Buckle the fuselage and let the wing on the impacted side fold away.
    local body=base*CF(0,.09*s,0)*A(-.18,0,-q*.23)
    rig.body:PivotTo(body)
    rig.prop:PivotTo(body*rig.at*A(.39,0,.68))
    for _,p in ipairs(rig.body:GetDescendants()) do
        if p:IsA("BasePart") and p.Transparency<1 then
            local at=body:ToObjectSpace(p.CFrame)
            local pos=at.Position
            if p.Name=="Plank" then
                local w=p.Size.X
                p.Size=V(w*.65,p.Size.Y,p.Size.Z)
                p.CFrame=p.CFrame*CF(-q*w*.175,0,0)
                local plank=piece(f.fx,"Splinter",p.Color,body*at*CF(q*w*.325,0,0),
                    V(w*.35,p.Size.Y,p.Size.Z),material.Wood)
                scatter(f,plank,plank.CFrame,base.RightVector*q*9+UP*15+base.LookVector*8,V(4,2,6),2.95,.2)
            elseif pos.X*q>1.48*s or p.Name=="Ski nose" then
                p.Parent=f.fx
                scatter(f,p,p.CFrame,UP*12+base.RightVector*q*8+base.LookVector*5,V(5,3,7),2.33,.16)
            elseif p.Name=="Drum" and pos.Z<0 then
                p.CFrame=p.CFrame*CF(0,-.116*s,.13*s)*A(.16,0,0)
            end
            p.Color=p.Color:Lerp(rgb(36,30,26),pos.Z<-.65*s and .86 or .52)
        end
    end
    for _,p in ipairs(rig.prop:GetChildren()) do
        if p:IsA("BasePart") then p.Color=rgb(54,47,40) end
    end
end

local function crushVan(f)
    local r=f.wreck
    local base,s=r.base,r.scale
    local sign=base:PointToObjectSpace(f.impact).X<0 and -1 or 1
    local drop={Roof=true,["Roof bevel"]=true,["Roof cap"]=true,["Roof gutter"]=true,
        ["Pressed rib"]=true,["Hood skin"]=true,["A pillar"]=true,["B pillar"]=true,
        ["Side rubber"]=true,["Splash guard"]=true,["Front seal"]=true,["Rear seam"]=true}
    for _,p in ipairs(r.body:GetDescendants()) do
        if p:IsA("BasePart") and p.Transparency<1 then
            local at=base:ToObjectSpace(p.CFrame)
            if drop[p.Name] then
                p.Parent=f.fx
                scatter(f,p,p.CFrame,UP*18+(p.Position-f.impact)*1.8,V(4,2,6),2.6,.18)
            else
                local a=at.Position/s
                local dent=clamp(1-(p.Position-f.impact).Magnitude/(9*s),0,1)
                local y=math.max(.15,a.Y*(.78-.33*dent))
                p.CFrame=base*CF(V(a.X*(1-.26*dent),y,a.Z*.91)*s)*at.Rotation*A(.19*dent,0,-.2*sign*dent)
                p.Size=V(p.Size.X*.88,p.Size.Y*(.74-.21*dent),p.Size.Z*.9)
                p.Color=p.Color:Lerp(rgb(26,23,21),.8)
            end
        end
    end
    for _,w in ipairs(r.wheels) do
        if w.model.Parent==r.root then
            w.model.Parent=f.fx
            scatter(f,w.model,base*w.at,UP*14+base.RightVector*sign*11+base.LookVector*6,V(8,2,3),3,s*r.radius,0,true)
            break
        end
    end
end

local function markWreck(f)
    local r=f.wreck
    if not r then return end
    if r.broken then
        if r.kind==1 and r.hit2 and not r.crushed then
            r.crushed=true
            crushVan(f)
        end
        return
    end
    r.broken=true
    r.root.Name=r.kind==1 and "TCK_Wreck" or "TCK_BiplaneWreck"
    if r.kind==1 then
        wreckVan(f)
        if r.hit2 then r.crushed=true crushVan(f) end
    else wreckPlane(f) end
end

-- Keep solid fragments with their owner, even across a skipped cinematic.
local function settle(f,s)
    if s.spark then s.part:Destroy() return end
    local target=f.wreck and f.wreck.root or f.pile
    if not target or not target.Parent then s.part:Destroy() return end
    local hit=workspace:Raycast(s.at+UP*.45,-UP*1500,f.ray)
    local pos=hit and hit.Position or s.at
    local frame=CF(pos+UP*s.r)*s.rot
    if s.wheel then
        s.part:PivotTo(frame)
    else
        local size=s.part.Size
        local rot=size.X<size.Y and size.X<size.Z and A(0,0,pi/2)
            or (size.Z<size.Y and A(pi/2,0,0) or CFrame.identity)
        s.part.CFrame=CF(pos+UP*(math.min(size.X,size.Y,size.Z)*.5+.014))*A(0,s.at.X%6,0)*rot
        s.part.Transparency=0
    end
    s.part.Parent=target
end
local function finishDebris(f)
    for _,s in ipairs(f.shards or {}) do settle(f,s) end
    f.shards={}
    f.fx:Destroy()
end
local function moveDebris(f,age,dt)
    for i=#f.shards,1,-1 do
        local s=f.shards[i]
        local t=age-s.delay
        if t>=s.life then
            settle(f,s)
            table.remove(f.shards,i)
        elseif t>0 then
            local h=math.min(t,dt,.09)
            if not s.settled then
                local v=s.v
                local dir=v*h-UP*(32*h*h)
                s.v=(v-UP*(64*h))*math.exp(-.32*h)
                local hit=dir.Magnitude>.0001 and workspace:Raycast(s.at,dir+dir.Unit*s.r,f.ray)
                if hit then
                    local n=hit.Normal
                    s.at=hit.Position+n*(s.r+.012)
                    local speed=s.v:Dot(n)
                    s.v=(s.v-n*speed)*.65-n*speed*(s.wheel and .54 or .31)
                    s.spin=s.spin*.61
                    s.settled=s.v.Magnitude<3
                else
                    s.at=s.at+dir
                end
                local w=s.spin*h
                s.rot=s.rot*A(w.X,w.Y,w.Z)
                local frame=CF(s.at)*s.rot
                if s.wheel then s.part:PivotTo(frame)
                elseif s.spark and s.v.Magnitude>.1 then
                    s.part.CFrame=CFrame.lookAt(s.at,s.at+s.v)
                else s.part.CFrame=frame end
            end
            if s.spark then
                s.part.Transparency=clamp((t/s.life-.65)/.35,0,1)
            end
        end
    end
end

local function burst(f)
    local fx=f.fx
    f.audio:one("boom",1,f.wreck and .77 or .94,0,f.wreck and 2.92 or 2.18)
    f.audio:one("fragments",f.wreck and 1 or .79,f.wreck and .86 or 1.08,.12,f.wreck and 2.41 or 1.68)
    local source=piece(fx,"Flash",rgb(255,222,140),CF(f.impact),V(.18,.18,.18),neon,Enum.PartType.Ball)
    f.glow=source
    f.light=make("PointLight",source,{Brightness=15,Range=35,Color=rgb(255,172,78),Shadows=false})
    localBurst(f,source)
    f.shards={}
    markWreck(f)
    if f.scene then
        if f.scene.battle then f.scene.battle:blastAt(f.impact) end
        f.pile=f.scene:pile()
        if f.wreck then f.scene:ignite(f.wreck) end
    end
    for i=1,26 do
        local a=i*2.4
        local v=(V(math.cos(a),math.random()*1.23,math.sin(a))+f.normal*.85)*math.random(11,30)
        v=v+f.normal*math.max(0,4-v:Dot(f.normal))
        local spark=i%4~=0
        local part=piece(fx,"Cinder",spark and (i%2==0 and amber or bulb) or steel,CF(f.impact),
            V(.062,.063,math.random(3,12)*.1),spark and neon or metal)
        scatter(f,part,CF(f.impact),v,V(12,3,7),.56+math.random()*.72,.034)
        f.shards[#f.shards].spark=spark
    end
end

local function boomStep(f,rig,dt)
    f.shot=f.shot+dt
    local t=f.shot
    if t>=.075 and not f.glow then
        if rig then
            rig.body:Destroy()
            rig.prop:Destroy()
        end
        burst(f)
    end
    local a=math.max(0,t-.075)
    local second=f.wreck and a>.16 and math.exp(-7*(a-.16)) or 0
    if f.glow then
        animateBurst(f,a)
        moveDebris(f,a,dt)
        f.light.Brightness=15*math.exp(-a*9)+second*5
        if f.engineLight then
            f.engineLight.Brightness=second*12+clamp((a-.16)*9,0,1)*(2.1+.63*math.sin(a*29)+.31*math.sin(a*42))
        end
        local size=.2+4*(1-math.exp(-a*30))
        f.glow.Size=V(size,size,size)
        f.glow.Transparency=clamp(a*5,0,1)
    end
    if not f.cam then return end
    local shock=a>0 and math.exp(-6*a)+second*.65 or 0
    local wobble=f.clean and 0 or shock*.032
    local pivot=f.impact+UP*math.min(2.6,a*1.7)
    if f.center then pivot=pivot:Lerp(f.center+UP*1.4,.76*(1-math.exp(-4*a))) end
    local eye=f.eye:Lerp(f.impact,.13*math.exp(-a*5))
    f.cam.CFrame=CFrame.lookAt(eye,pivot)*A(math.sin(84*a)*wobble,math.cos(62*a)*wobble,math.sin(48*a)*wobble*.46)
    f.cam.Focus=CF(pivot)
    f.cam.FieldOfView=64+8*(1-math.exp(-a*3))+shock*5
end


-- Sweep hull and wings along the entire travelled segment, even on slow frames.
local sweepZones={
    {CF(0,0,-.26),V(.74,.74,5.64)},
    {CF(0,0,.24),V(3.55,.18,2.82)},
    {CF(0,0,1.49),V(7.16,.25,1.05)},
    {CF(-3.52,.23,1.72),V(.16,1.26,.71)},
    {CF(3.52,.23,1.72),V(.16,1.26,.71)}
}
-- Cosmetic vehicles have CanQuery=false. Sweep the very same five flight
-- volumes against a few oriented parked-van boxes, without changing map queries.
-- Coordinates are in unscaled GLB space, with the origin between the axles.
local vanBoxes={
    {V(0,2.95,1.77),V(2.46,2.19,4.42)}, -- cabin rear and load compartment
    {V(0,2.41,-3.39),V(2.44,1.65,.97)},
    {V(0,4.45,-2.92),V(2.39,.45,.53)},
    {V(0,1.82,-5.17),V(2.39,1.15,.91)},
    {V(0,3,-4.58),V(2.4,.34,.45)}
}
for _,x in ipairs(sides) do
    for _,z in ipairs(axles) do
        table.insert(vanBoxes,{V(x*track,radius,z),V(.39,radius,.82)})
    end
end
local planeBoxes={
    {V(0,1.6,0),V(1.18,1.24,2.13)},
    {V(0,.32,-.74),V(4.44,.095,.64)},
    {V(0,2.95,-1.02),V(4.58,.095,.64)},
    {V(0,1.65,-2.36),V(1.35,1.35,.14)}
}
local quadZones={{CF(0,0,0),V(1.89,.58,1.88)},{CF(0,-.303,-.05),V(.36,.36,1.72)},{CF(0,.58,.67),V(.26,.64,.24)}}
local worldAxes={V(1,0,0),UP,V(0,0,1)}
local function nearVan(van,p,extra)
    if not van or van.root.Parent~=workspace then return false end
    return (p-van.base.Position).Magnitude<=8.7*van.scale+extra
end
local function projected(half,n)
    return abs(n.X)*half.X+abs(n.Y)*half.Y+abs(n.Z)*half.Z
end
local function sweepVan(van,from,to,size,limit)
    local base,s=van.base,van.scale
    local center=base:PointToObjectSpace(from.Position)/s
    local delta=base:PointToObjectSpace(to.Position)/s-center
    local half=size/(2*s)
    local mid=from:Lerp(to,.5)
    local axes={}
    for i,axis in ipairs({mid.RightVector,mid.UpVector,mid.LookVector}) do
        axes[i]=V(axis:Dot(base.RightVector),axis:Dot(base.UpVector),-axis:Dot(base.LookVector))
    end
    -- Continuous separating-axis test with rotation sampled at mid-step.
    local tests={}
    local function add(n)
        if n.Magnitude<.0001 then return end
        n=n.Unit
        local r=abs(n:Dot(axes[1]))*half.X+abs(n:Dot(axes[2]))*half.Y+abs(n:Dot(axes[3]))*half.Z
        tests[#tests+1]={n,r,n:Dot(delta)}
    end
    for _,a in ipairs(worldAxes) do add(a) end
    for _,a in ipairs(axes) do
        add(a)
        for _,b in ipairs(worldAxes) do add(a:Cross(b)) end
    end
    local function interval(offset,extent)
        local enter,leave=0,math.min(1,limit)
        local normal
        for _,test in ipairs(tests) do
            local n,r,speed=test[1],test[2],test[3]
            local h=r+projected(extent,n)+.0001 -- include exact shared seams
            local p=n:Dot(offset)
            if abs(speed)<.000001 then
                if abs(p)>h then return end
            else
                local t1,t2=(-h-p)/speed,(h-p)/speed
                if t1>t2 then t1,t2=t2,t1 end
                if t1>=enter then
                    enter=t1
                    normal=speed<0 and n or -n
                end
                leave=math.min(leave,t2)
                if leave<enter then return end
            end
        end
        if not normal then normal=delta.Magnitude>.00001 and -delta.Unit or UP end
        return enter,normal
    end
    local hit
    -- Cull tiles outside the swept segment before doing the full axis tests.
    local reach=half.Magnitude
    local last=center+delta*math.min(1,limit)
    local lowX,highX=math.min(center.X,last.X)-reach,math.max(center.X,last.X)+reach
    local lowY,highY=math.min(center.Y,last.Y)-reach,math.max(center.Y,last.Y)+reach
    local lowZ,highZ=math.min(center.Z,last.Z)-reach,math.max(center.Z,last.Z)+reach
    for _,box in ipairs(van.boxes or (van.kind==2 and planeBoxes or vanBoxes)) do
        local extent=box[2]
        local t,normal
        local c=box[1]
        if not box[3] and c.X+extent.X>=lowX and c.X-extent.X<=highX
            and c.Y+extent.Y>=lowY and c.Y-extent.Y<=highY and c.Z+extent.Z>=lowZ and c.Z-extent.Z<=highZ then
            t,normal=interval(center-c,extent)
        end
        if t and t<limit then
            local p=center+delta*t-box[1]
            local at=box[1]+V(clamp(p.X,-extent.X,extent.X),clamp(p.Y,-extent.Y,extent.Y),
                clamp(p.Z,-extent.Z,extent.Z))
            limit=t
            hit={van=van,Position=base.Position+base:VectorToWorldSpace(at*s),
                Normal=base:VectorToWorldSpace(normal)}
        end
    end
    return hit,limit
end
local function sweep(f,nextFrame)
    local targets={}
    local reach=6+(nextFrame.Position-f.pos).Magnitude
    local function collect(r)
        if nearVan(r,f.pos,reach) and (not r.hit or (r.kind==1 and not r.hit2)) then table.insert(targets,r) end
    end
    for _,r in pairs(f.slots) do collect(r) end
    for _,peer in pairs(f.scene.peers) do
        collect(peer.v) collect(peer.p)
        for _,r in pairs(peer.parked or {}) do if r.kind<=2 then collect(r) end end
    end
    local distance=math.huge
    local result
    for _,zone in ipairs(f.quad and quadZones or sweepZones) do
        local from=f.frame*zone[1]
        local to=nextFrame*zone[1]
        local delta=to.Position-from.Position
        local hit=delta.Magnitude>.00001 and workspace:Blockcast(from,zone[2],delta,f.contact)
        -- Invisible non-solid trigger volumes are not scenery. Still hit glass,
        -- decorative map meshes, solid barriers, water and terrain.
        if hit and hit.Instance and hit.Instance:IsA("BasePart")
            and not hit.Instance.CanCollide and hit.Instance.Transparency>=.99 then
            hit=workspace:Blockcast(from,zone[2],delta,f.ray)
        end
        if hit and hit.Distance/delta.Magnitude<distance then
            distance=hit.Distance/delta.Magnitude
            -- RaycastResult is userdata; never look up custom fields on it.
            result=f.scene.battle:identify(hit.Instance,{Position=hit.Position,Normal=hit.Normal})
        end
        for _,van in ipairs(targets) do
            local contact,t=sweepVan(van,from,to,zone[2],distance)
            if contact then result,distance=contact,t end
        end
    end
    local probe=f.scene.battle:probe(f,f.pos,nextFrame.Position,result)
    if probe and probe~=result then
        local len=(nextFrame.Position-f.pos).Magnitude
        if len>.00001 then distance=(probe.Position-f.pos).Magnitude/len end
        result=probe
    end
    return result,clamp(distance,0,1)
end
local function clearEye(f,origin,offset)
    local hit=workspace:Raycast(origin,offset,f.ray)
    return hit and origin+offset.Unit*math.max(.08,hit.Distance-.48) or origin+offset
end
-- Capture only while flying. A menu, chat or RMB temporarily owns the pointer.
local function releaseMouse(f,temporary)
    local state=f.pointer
    if state then
        if temporary then
            -- A first-person game may already have locked the mouse before launch.
            f.input.MouseBehavior=Enum.MouseBehavior.Default
            f.input.MouseIconEnabled=true
        else
            f.input.MouseBehavior=state.behavior
            f.input.MouseIconEnabled=state.icon
            f.pointer=nil
        end
    end
    f.mouse=false
end
local function readControls(f,panel)
    local input=f.input
    f.paused=panel.unfocused or panel.inMenu or (panel.menu and panel.menu.Visible)
        or input:GetFocusedTextBox()
    if f.paused or not input.MouseEnabled or input:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
        if f.mouse then f.targetYaw,f.targetPitch=f.yaw,f.pitch end
        releaseMouse(f,true)
        return
    end
    local reset=not f.mouse
    if not f.pointer then
        f.pointer={behavior=input.MouseBehavior,icon=input.MouseIconEnabled}
    end
    input.MouseBehavior=Enum.MouseBehavior.LockCenter
    input.MouseIconEnabled=false
    f.mouse=true
    -- Read once per rendered frame, not once per collision substep.
    local d=input:GetMouseDelta()
    if reset or f.t<.16 then return end
    local gain=.0031*panel.sensitivity
    f.targetYaw=f.yaw+clamp(f.targetYaw-f.yaw-clamp(d.X,-240,240)*gain,-.96,.96)
    f.targetPitch=clamp(f.targetPitch-clamp(d.Y,-200,200)*gain*.86,-1.34,1.34)
end

local function axis(f,ui,input,dt)
    local keys=Enum.KeyCode
    local function held(name,key)
        return not f.paused and (ui.held[name] or input:IsKeyDown(key)) and 1 or 0
    end
    local turn=held("left",keys.A)-held("right",keys.D)
    local pitch=held("up",keys.Space)-math.max(held("down",keys.LeftControl),held("down",keys.RightControl))
    local throttle=held("fast",keys.W)-held("slow",keys.S)
    if f.quad then
        local launch=clamp(f.t/.44,0,1)
        local strafe=turn
        if not input.MouseEnabled then
            f.targetYaw=f.targetYaw+turn*dt*2.52
            strafe=0
        end
        local dy=clamp((f.targetYaw-f.yaw)*(1-math.exp(-16*dt)),-4.8*dt,4.8*dt)
        f.yaw=f.yaw+dy
        f.pitch=damp(f.pitch,f.targetPitch,16,dt)
        f.turn=damp(f.turn,dy/(4.8*dt),12,dt)
        f.roll=damp(f.roll,.43*f.turn+.35*strafe,9,dt)
        local yaw=A(0,f.yaw,0)
        local aim=yaw*A(f.pitch,0,0)
        local target=aim.LookVector*throttle*(throttle<0 and 34 or 78)-yaw.RightVector*strafe*33+UP*pitch*31
        if f.t<.44 then target=UP*6.8+target*launch end
        if f.t<(f.braking or 0) then target=ZERO end
        f.v=f.v:Lerp(target,1-math.exp(-dt*(target.Magnitude<.01 and 8.8 or 5.2)))
        f.speed=f.v.Magnitude
        f.spin=(f.spin+dt*(41+f.speed*.6))%(pi*2)
        local nextFrame=CF(f.pos+f.v*dt)*yaw*A(-.23*throttle*launch,0,f.roll)
        local hit,fraction=sweep(f,nextFrame)
        f.frame=hit and f.frame:Lerp(nextFrame,fraction) or nextFrame
        f.pos=f.frame.Position
        return hit
    end
    local launch=clamp((f.t-.18)/.5,0,1)
    if not input.MouseEnabled then
        -- Touch and keyboard retain spring-centred vertical control.
        f.targetPitch=pitch*1.04
    elseif pitch~=0 then
        f.targetPitch=clamp(f.targetPitch+pitch*dt*1.48,-1.34,1.34)
    end
    f.targetYaw=f.targetYaw+turn*dt*1.78*launch
    local dy=clamp((f.targetYaw-f.yaw)*(1-math.exp(-11*dt)),-2.36*dt,2.36*dt)*launch
    f.yaw=f.yaw+dy
    local desired=.21+(f.targetPitch-.21)*launch
    f.pitch=f.pitch+clamp((desired-f.pitch)*(1-math.exp(-10*dt)),-2.18*dt,2.18*dt)
    f.turn=damp(f.turn,dy/(dt*2.36),8.6,dt)
    f.roll=damp(f.roll,f.turn*.85,10,dt)
    local cruise=throttle>0 and 151.5 or (throttle<0 and 43.5 or 96)
    f.speed=damp(f.speed,cruise,2.8,dt)
    f.spin=(f.spin+dt*(22+f.speed*.34))%(pi*2)
    local orientation=A(0,f.yaw,0)*A(f.pitch,0,f.roll)
    local nextFrame=CF(f.pos+orientation.LookVector*f.speed*dt)*orientation
    local hit,fraction=sweep(f,nextFrame)
    f.frame=hit and f.frame:Lerp(nextFrame,fraction) or nextFrame
    f.pos=f.frame.Position
    return hit
end

local function canopy()
    local model=make("Model",workspace,{Name="TCK_Canopy"})
    local seams=rgb(65,72,61)
    -- Arched cells with open intake lips, fabric seams and four risers.
    for i=-5,5 do
        local a=i*.19
        local frame=CF(math.sin(a)*5.35,2.1+math.cos(a)*5.35,0)*A(0,0,-a)
        local c=abs(i)==4 and gold or (i%2==0 and rgb(67,91,67) or rgb(95,114,80))
        piece(model,"Cell",c,frame,V(1.04,.46,3.8))
        piece(model,"Leading edge",c,frame*CF(0,-.062,-1.89)*A(.18,0,0),V(1.039,.322,.38))
        piece(model,"Intake",seams,frame*CF(0,-.091,-2.083),V(.83,.18,.035))
        piece(model,"Seam",seams,frame*CF(.489,.234,0),V(.038,.024,3.76))
        if i%2~=0 then
            for _,side in ipairs(sides) do
                rod(model,"Line",ink,V(i>0 and .75 or -.75,.42,side*.26),
                    (frame*CF(0,-.19,side*1.59)).Position,.024,.024)
            end
        end
    end
    for _,q in ipairs(sides) do
        rod(model,"Harness",seams,V(q*.36,-.57,-.46),V(q*.75,.47,.26),.125,.079)
    end
    model.WorldPivot=CFrame.identity
    return model
end
local function poseCanopy(model,root,t)
    model:PivotTo(root.CFrame*A(.06*math.sin(1.82*t),0,.085*math.sin(t*2.7)))
end

local function packHit(p,n)
    return {p.X,p.Y,p.Z,n.X,n.Y,n.Z}
end
local function unpackHit(h)
    return V(h[1],h[2],h[3]),V(h[4],h[5],h[6]).Unit
end

-- Effects run independently of camera ownership, including on observers.
local function sceneState(audio,ray,slots)
    local self={fx={},peers={},now=0,fires={},road=ray}
    function self:pile()
        if not self.rubble then self.rubble=make("Folder",workspace,{Name="TCK_Fragments"}) end
        return self.rubble
    end
    function self:ignite(r)
        if self.fires[r] then self.fires[r].part:Destroy() end
        local p=piece(r.root,"Embers",amber,r.base*CF(0,1.9*r.scale,(r.kind==1 and -3.72 or -1.6)*r.scale),
            V(.15,.15,.15),neon)
        local flame=make("Fire",p,{Size=6*r.scale,Heat=7,Color=rgb(255,154,57),SecondaryColor=rgb(230,68,18)})
        local smoke=make("Smoke",p,{Color=rgb(51,48,44),Size=7,RiseVelocity=6,Opacity=.38})
        local light=make("PointLight",p,{Range=16*r.scale,Color=rgb(255,132,52),Brightness=2})
        self.fires[r]={part=p,flame=flame,smoke=smoke,light=light,untilTime=self.now+15}
    end
    function self:event(kind,h,target)
        self.last={i=math.random(1,1000000000),k=kind,h=h}
        self.untilTime=self.now+1.35
        if target and target.owner then
            self.last.to=target.owner
            self.last.id=target.id
            self.last.slot=target.kind==1 and "v" or "p"
        end
    end
    function self:blast(h,rig,silent)
        local p,n=unpackHit(h)
        local f={scene=self,impact=p,normal=n,frame=rig and rig.base or CF(p),wreck=rig,
            fx=make("Folder",workspace,{Name="TCK_Impact"}),audio=audio,ray=ray,shot=.075,shards={}}
        if rig then
            if rig.hit and rig.kind==1 then rig.hit2=h else rig.hit=h end
            f.center=rig.base.Position+UP*((rig.kind==1 and 2.85 or 1.65)*rig.scale)
        end
        if silent then
            f.instant=true
            markWreck(f)
            finishDebris(f)
            return
        end
        if #self.fx>=10 then finishDebris(table.remove(self.fx,1)) end
        table.insert(self.fx,f)
        burst(f)
    end
    function self:closeChute()
        local c=self.chute
        if not c then return end
        self.chute=nil
        c.model:Destroy()
        c.vel:Destroy()
        c.att:Destroy()
    end
    function self:jump(m)
        self:closeChute()
        local c={root=m.root,hum=m.hum,char=m.char,t=0,model=canopy()}
        self.chute=c
        c.att=make("Attachment",m.root,{Name="TCK_Risers"})
        c.vel=make("LinearVelocity",m.root,{Name="TCK_Glide",Attachment0=c.att,
            RelativeTo=Enum.ActuatorRelativeTo.World,VelocityConstraintMode=Enum.VelocityConstraintMode.Vector,
            ForceLimitsEnabled=false,VectorVelocity=UP*-8})
        poseCanopy(c.model,c.root,0)
        audio:one("fabric",1,.77)
    end
    function self:step(dt)
        self.now=self.now+dt
        for r,v in pairs(self.falling or {}) do
            if not r.root.Parent then self.falling[r]=nil
            else
                v.speed=math.min(99,v.speed+58*dt)
                local step=math.min(v.speed*dt,v.distance)
                v.distance=v.distance-step
                local delta=UP*(-step)
                r.body:PivotTo(r.body.WorldPivot+delta)
                r.prop:PivotTo(r.prop.WorldPivot+delta)
                local fire=self.fires[r]
                if fire then fire.part.CFrame=fire.part.CFrame+delta end
                if v.distance<=0 then self.falling[r]=nil end
            end
        end
        for r,v in pairs(self.fires) do
            local left=v.untilTime-self.now
            if left<=0 or not r.root.Parent then
                v.part:Destroy()
                self.fires[r]=nil
            else
                local intensity=math.min(1,left/2)*(.91+.09*math.sin(left*13))
                v.light.Brightness=2.3*intensity
                v.flame.Size=math.max(2,7*r.scale*intensity)
                v.smoke.Opacity=.34*intensity
            end
        end
        local c=self.chute
        if c then
            c.t=c.t+dt
            local root=c.root
            if not root.Parent or not c.hum.Parent or c.hum.Health<=0 or c.hum.Sit or not c.vel.Parent
                or workspace:Raycast(root.Position,-UP*(height(c.hum,root,c.char)+.33),ray) then
                self:closeChute()
            else
                c.vel.VectorVelocity=c.hum.MoveDirection*18-UP*(11+7*math.exp(-c.t*5))
                poseCanopy(c.model,root,c.t)
            end
        end
        local g=self.glide
        if g then
            local r=g.rig
            local left=math.min(dt,.25)
            while left>.00001 do
                local step=math.min(left,.025)
                left=left-step
                g.t=g.t+step
                g.v=g.v*math.exp(-.095*step)-UP*(step*24*clamp(g.t*1.28,0,1))
                local change=g.v*step
                local hit
                for _,box in ipairs(planeBoxes) do
                    local origin=r.base*CF(box[1]*r.scale)
                    local touch=workspace:Blockcast(origin,box[2]*(2*r.scale),change,g.ray)
                    if touch and (not hit or touch.Distance<hit.Distance) then hit=touch end
                end
                local floor=workspace:Raycast(r.base.Position+UP*.4,change-UP*.45,g.ray)
                if hit or floor then
                    hit=hit or floor
                    local p=hit.Position
                    local normal=hit.Normal
                    local stop=r.base.Position+change.Unit*math.min(change.Magnitude,hit.Distance)
                    if normal.Y>.52 then stop=V(stop.X,p.Y,stop.Z) end
                    r.base=CF(stop)*A(0,g.yaw,0)
                    self.glide=nil
                    self:blast(packHit(p,normal),r)
                    self.changed()
                    break
                end
                r.base=r.base+change
                r.angle=(r.angle+step*17)%(pi*2)
                g.pitch=damp(g.pitch,clamp(math.atan2(g.v.Y,g.speed),-.98,.4),3.7,step)
                g.roll=damp(g.roll,.48*math.sin(g.t*1.46),1.2,step)
                planePose(r,r.base,g.pitch,g.roll)
                if r.base.Position.Y<workspace.FallenPartsDestroyHeight or g.t>40 then
                    self.glide=nil
                    dispose(r)
                    slots[2]=nil
                    self.changed()
                    break
                end
            end
        end
        for i=#self.fx,1,-1 do
            local f=self.fx[i]
            if f.shot>3.36 or not f.fx.Parent then
                finishDebris(f)
                table.remove(self.fx,i)
            else boomStep(f,nil,dt) end
        end
    end
    function self:reset()
        self:closeChute()
        self.falling=nil
        self.glide,self.last=nil,nil
        for _,f in ipairs(self.fx) do f.fx:Destroy() end
        self.fx={}
        for _,v in pairs(self.fires) do v.part:Destroy() end
        self.fires={}
        if self.rubble then self.rubble:Destroy() self.rubble=nil end
    end
    return self
end

local function impact(f,ui,hit,rig)
    releaseMouse(f)
    f.shot=0
    local target=hit.van
    local h=packHit(hit.Position,hit.Normal)
    if target then
        f.wreck=target
        if target==f.slots[2] then f.scene.glide=nil end
        if target.hit then target.hit2=h else target.hit=h end
        if not f.quad and target.kind==1 then target.hit2=h end
        f.center=target.base.Position+UP*((target.kind==1 and 2.85 or 1.65)*target.scale)
    end
    if target and target.owner then target.pending=f.scene.now+1.4 end
    if not target or target.owner then f.scene:event(1,h,target)
    else f.scene.last=nil end
    f.audio:stop()
    f.audio:one("impact",.78,1.06,0,.81)
    f.normal=hit.Normal
    f.impact=hit.Position+hit.Normal*.28
    ui.hud.Visible=false
    ui.replay.Visible=true
    if f.color then f.color.Enabled=false end
    -- Pick the clearest reverse angle. Avoid placing the replay camera in a wall.
    local back=-f.frame.LookVector
    local side=f.frame.RightVector
    local best=-math.huge
    for _,q in ipairs({1,-1,0}) do
        local offset=back*13+side*(q*10)+UP*6
        if f.wreck then
            offset=(back*15+side*(q*12)+UP*8)*f.wreck.scale
        end
        offset=offset+hit.Normal*math.max(0,5-offset:Dot(hit.Normal))
        local eye=clearEye(f,f.impact,offset)
        local d=(eye-f.impact).Magnitude
        if d>best then f.eye,best=eye,d end
    end
    -- Materialize damage immediately so aborting the replay cannot undo it.
    boomStep(f,rig,.075)
    f.scene.battle:contact(f,hit)
end

local function pilotView(f,ui,tr,dt)
    f.range=(f.pos-f.start).Magnitude
    if f.t>=(f.checkLink or 0) then
        f.checkLink=f.t+.16
        local path=f.start-f.pos
        f.obstructed=path.Magnitude>6 and workspace:Raycast(f.pos,path,f.ray)~=nil
    end
    -- Smooth reception and correlated dropouts. The vehicle simulation never stalls.
    local loss=(f.range/1450)^1.23+abs(f.turn)*.083+(f.obstructed and .49 or 0)
    local fade=.043*math.sin(f.t*4.6)+.026*math.sin(f.t*8.97)
    f.signal=damp(f.signal,clamp(1-loss*(1+fade),.025,1),f.obstructed and 8 or 3.4,dt)
    local weak=1-f.signal
    f.drift=((f.drift or 0)+dt*weak*(.74+.37*math.sin(f.t*6)))%1
    if f.t>=f.nextGlitch then
        f.nextGlitch=f.t+.16+(.4+math.random())/(.2+weak*3.1)
        if math.random()<weak*1.35 then
            f.glitchUntil=f.t+.025+math.random()*.14*weak
            f.drift=math.random()
        end
    end
    local ext=f.chase
    local noisy=not (f.clean or ext)
    local glitch=noisy and f.t<f.glitchUntil
    if f.color then
        f.color.Enabled=noisy
        f.color.Saturation=glitch and -.96 or -.08-weak*.65
        f.color.Contrast=.15+weak*.19
        f.color.Brightness=glitch and -.092 or 0
    end
    local shake=noisy and (.00021+weak^2*.006) or 0
    if glitch then shake=shake+.005 end
    local aim=CF(f.pos)*A(0,f.yaw,0)*A(f.pitch,0,f.roll*(ext and .18 or .6))
    if ext then
        local eye=clearEye(f,f.pos,aim:VectorToWorldSpace(f.quad and V(0,1.52,5.25) or V(0,2.7,10.8)))
        f.cam.CFrame=CFrame.lookAt(eye,f.pos+aim.LookVector*3,aim.UpVector)
    else
        local pos=clearEye(f,f.pos,aim.LookVector*(f.quad and .84 or 3.19))
        if not glitch or weak<.64 or f.t>=(f.sample or 0) then
            f.cam.CFrame=CF(pos)*aim.Rotation*A(math.sin(f.t*81)*shake,math.sin(f.t*45)*shake,0)
            f.sample=f.t+.071
        end
    end
    f.cam.Focus=CF(f.pos+aim.LookVector*(ext and 1 or 18))
    f.cam.FieldOfView=damp(f.cam.FieldOfView,(ext and 66 or (f.quad and 87 or 76))+f.speed*.093,5,dt)
    telemetry(ui,f,tr,not f.clean)
end


local function remoteControl(api,user,input,tr,avatar,filters,ground,overlap,buttons,getGui,occupied,audio,slots)
    local self={clean=false,sensitivity=1,kind=3,pads={}}
    if input.WindowFocusReleased and input.WindowFocused then
        api:Connect(input.WindowFocusReleased,function() self.unfocused=true end)
        api:Connect(input.WindowFocused,function() self.unfocused=false end)
    end
    local gameUI=game:GetService("GuiService")
    if gameUI then
        api:Connect(gameUI.MenuOpened,function() self.inMenu=true end)
        api:Connect(gameUI.MenuClosed,function() self.inMenu=false end)
    end
    local ui
    local function warnUser(ru,en) api:Notify(tr(ru,en),"warning") end
    local function closeCard()
        if ui then ui.card.Visible=false end
        self.open=false
    end
    local function finish()
        local f=self.flight
        self.flight=nil
        if not f then return end
        -- Restore independent resources first, even if a GUI or the map was removed.
        releaseMouse(f)
        if f.root.Parent then f.root.Anchored=f.anchored end
        if f.hum.Parent then f.hum.AutoRotate=f.auto end
        if f.color then f.color:Destroy() end
        if f.cam.Parent then
            f.cam.CFrame=f.oldView
            f.cam.Focus=f.oldFocus
            f.cam.FieldOfView=f.oldFov
            f.cam.CameraType=f.oldType
        end
        if f.fx then finishDebris(f) end
        audio:stop()
        ui.hud.Visible=false
        ui.replay.Visible=false
        ui.held={}
        ui.touch,ui.dx,ui.dy=nil,0,0
        local rig=self.rig
        if rig then
            if rig.body.Parent then rig.body:Destroy() end
            if rig.prop.Parent then rig.prop:Destroy() end
            rig.spent=true
            rig.led.Color=amber
        end
    end
    function self:selectPad(kind)
        self.kind=kind
        if self.rig and self.rig.kind==kind then return end
        for i=#self.pads,1,-1 do
            if self.pads[i].kind==kind then self.rig=self.pads[i] return end
        end
    end
    function self:removePad(r)
        if not r or self.flight then return end
        if self.rig==r then closeCard() self.rig=nil end
        for i,pad in ipairs(self.pads) do
            if pad==r then table.remove(self.pads,i) break end
        end
        dispose(r)
        if not self.rig then
            self.rig=self.pads[#self.pads]
            self:selectPad(self.kind)
        end
    end
    function self:stopUsing()
        finish()
        closeCard()
    end
    function self:clear()
        self:stopUsing()
        for _,pad in ipairs(self.pads) do dispose(pad) end
        self.rig,self.pads=nil,{}
    end
    function self:intercept()
        local f=self.flight
        if f and not f.shot then impact(f,ui,{Position=f.pos,Normal=UP},self.rig) end
    end
    function self:near(pick)
        if self.flight or occupied() or not self.rig then return false end
        local char,hum,root=avatar()
        if not root or hum.PlatformStand then return false end
        filters(char)
        local best,distance=nil,10.001
        for i=#self.pads,1,-1 do
            local pad=self.pads[i]
            if (pick or pad==self.rig) and pad.root.Parent==workspace then
                local path=pad.base.Position+UP*1.6-root.Position
                if (path.Magnitude<distance or (pad==self.rig and path.Magnitude==distance)) and (path.Magnitude<.01 or not workspace:Raycast(root.Position,path,self.ray)) then
                    best,distance=pad,path.Magnitude
                end
            end
        end
        if pick==true and best then self.rig=best self.kind=best.kind end
        return best~=nil
    end
    local function findPad(root,foot)
        local look=root.CFrame.LookVector
        local level=CF(root.Position)*A(0,math.atan2(-look.X,-look.Z),0)
        for _,p in ipairs({V(5.5,0,-1.3),V(-5.5,0,-1.3),V(0,0,-5.6),V(0,0,5.6),V(7,0,6),V(-7,0,6),V(6,0,-7),V(-6,0,-7)}) do
            local origin=(level*CF(p)).Position
            local hit=ground(origin,foot+2.25)
            if hit and hit.Normal.Y>.94 and abs(root.Position.Y-foot-hit.Position.Y)<1.6
                and not workspace:Raycast(root.Position,origin-root.Position,self.ray) then
                local base=CF(hit.Position)*level.Rotation
                local box=base*CF(0,self.kind==4 and 1.66 or 2.24,0)
                local bounds=self.kind==4 and V(3.28,3.04,3.28) or V(7.46,4.2,6.42)
                local occupiedByVan=false
                for _,van in pairs(slots) do
                    if nearVan(van,box.Position,6) and sweepVan(van,box,box,bounds,1) then occupiedByVan=true end
                end
                for _,pad in ipairs(self.pads) do
                    local gap=(pad.kind==4 and 1.65 or 3.64)+bounds.X*.5
                    if (base.Position-pad.base.Position).Magnitude<gap then occupiedByVan=true end
                end
                if not occupiedByVan and #workspace:GetPartBoundsInBox(box,bounds,overlap)==0 then
                    local stable=true
                    for _,z in ipairs(self.kind==4 and {1.36,-1.36} or {2.22,-2.22}) do
                        local edge=ground((base*CF(0,.6,z)).Position,1.14)
                        if not edge or abs(edge.Position.Y-hit.Position.Y)>.42 then stable=false end
                    end
                    if stable then return base end
                end
            end
        end
    end
    local function deploy(refill)
        local char,hum,root=avatar()
        if not root or hum.PlatformStand or hum.FloorMaterial==material.Air then
            return warnUser("Встань на землю.","Stand on the ground first.")
        end
        filters(char)
        self.ray=RaycastParams.new()
        self.ray.FilterType=Enum.RaycastFilterType.Exclude
        self.ray.FilterDescendantsInstances={char}
        self.ray.RespectCanCollide=true
        if refill and (not self.rig or not self.rig.spent or not self:near()) then
            return warnUser("Подойди к пустой установке.","Move closer to an empty launcher.")
        end
        local base=refill and self.rig.base or findPad(root,height(hum,root,char))
        if not base then return warnUser("Нужно больше места на ровной земле.","Find a clear, level area.") end
        if not ui then
            local gui=getGui()
            if not gui then return warnUser("Нет доступа к PlayerGui.","PlayerGui is unavailable.") end
            ui=remotePanel(api,input,tr,gui,function(key) self:command(key) end)
        end
        local nextRig=newRig(self.kind,false,1,false)
        nextRig.base=base
        nextRig.rack:PivotTo(base)
        dronePose(nextRig,base*(nextRig.mount or launchMount),.45)
        closeCard()
        local index,first,n=nil,nil,0
        for i,pad in ipairs(self.pads) do
            if pad.kind==self.kind then
                first,n=first or pad,n+1
                if refill and self.rig==pad then index=i end
            end
        end
        if index then
            dispose(self.rig)
            self.pads[index]=nextRig
        else
            if n==5 then self:removePad(first) end
            self.pads[#self.pads+1]=nextRig
        end
        self.rig=nextRig
        nextRig.root.Parent=workspace
        audio:one("latch",.97,.92)
    end
    local function open()
        if not self:near() then
            return warnUser("Подойди к установке или вызови новую.","Move closer or deploy a new launcher.")
        end
        fitPanel(ui,workspace.CurrentCamera)
        self.open=true
        ui.title.Text=self.rig.kind==4 and tr("FPV   /   ПУЛЬТ","FPV   /   CONSOLE") or tr("ГЕРАНЬ   /   ПУЛЬТ","GERAN   /   CONSOLE")
        audio:one("chime")
        ui.note.Text=self.rig.spent and tr("Установка пуста","Launcher empty") or tr("Готова к запуску","Ready to launch")
        ui.launch.Text=self.rig.spent and tr("ПОПОЛНИТЬ   /   R","REFILL   /   R") or tr("ЗАПУСК    /    R","LAUNCH    /    R")
        ui.card.Visible=true
    end
    local function launch()
        if not self.open or not self:near() then closeCard() return end
        if self.rig.spent then deploy(true) open() return end
        local char,hum,root=avatar()
        local cam=workspace.CurrentCamera
        if not cam or not root or hum.FloorMaterial==material.Air then
            return warnUser("Сначала встань на землю.","Stand on the ground first.")
        end
        self.scene.battle:off()
        local base=self.rig.base
        local frame=base*(self.rig.mount or launchMount)
        local look=base.LookVector
        local f={char=char,hum=hum,root=root,anchored=root.Anchored,auto=hum.AutoRotate,cam=cam,
            oldType=cam.CameraType,oldFov=cam.FieldOfView,oldFocus=cam.Focus,oldView=cam.CFrame,
            clean=self.clean,t=0,nextHUD=0,nextGlitch=.74,glitchUntil=0,range=0,signal=1,spin=.45,turn=0,speed=9,pitch=.21,
            yaw=math.atan2(-look.X,-look.Z),roll=0,start=frame.Position,frame=frame,pos=frame.Position,ray=self.ray}
        f.targetPitch,f.targetYaw=0,f.yaw
        f.quad=self.rig.kind==4
        if f.quad then f.pitch,f.speed,f.v=0,0,ZERO end
        f.slots,f.input,f.scene=slots,input,self.scene
        self.scene:event(3)
        f.contact=RaycastParams.new()
        f.contact.FilterType=Enum.RaycastFilterType.Exclude
        f.contact.FilterDescendantsInstances={char,self.rig.root}
        self.flight=f
        closeCard()
        root.Anchored=true
        hum.AutoRotate=false
        hum.Jump=false
        if self.menu and self.menu.Visible and api.SetMenuVisibleInstant then
            api:SetMenuVisibleInstant(false)
        end
        cam.CameraType=Enum.CameraType.Scriptable
        f.fx=make("Folder",workspace,{Name="TCK_LocalFX"})
        pcall(function()
            f.color=make("ColorCorrectionEffect",cam,{Name="Downlink",TintColor=rgb(211,237,225),
                Saturation=-.48,Contrast=.13,Enabled=not self.clean})
        end)
        f.audio=audio
        audio:stop()
        audio:one("relay",1.18,.88)
        audio:one("launch",1,.80,.045,1.22)
        self.rig.led.Color=amber
        ui.hud.Visible=true
        pilotView(f,ui,tr,1)
    end
    local function process(key)
        local f=self.flight
        if f then
            if key=="abort" then finish() audio:one("chime",.78,.76)
            elseif not f.shot and key=="level" then
                f.targetPitch,f.targetYaw=0,f.yaw
                if f.quad then f.braking=f.t+.36 end
            elseif not f.shot and key=="view" then f.chase=not f.chase audio:one("click",1,1.08)
            elseif not f.shot and key=="filter" then
                self.clean=not self.clean
                f.clean=self.clean
                audio:one("relay",.72,f.clean and .88 or 1.08)
            end
        elseif key=="close" or (key=="panel" and self.open) then closeCard() audio:one("click",1,.84)
        elseif not occupied() then
            if key=="remove" then self:removePad(self.rig) audio:one("latch",.86,1.17)
            elseif key=="launch" then launch()
            elseif key=="deploy" then deploy()
            elseif key=="refill" then deploy(true)
            elseif key=="panel" then open() end
        end
        buttons()
    end
    function self:command(key)
        local ok,err=pcall(process,key)
        if not ok then
            self:clear()
            buttons()
            api:Notify(tr("Пульт отключён. ","Console closed. ")..tostring(err):sub(1,140),"error")
        end
    end
    function self:tick(dt)
        local f=self.flight
        if not f then
            if self.rig and self.rig.root.Parent~=workspace then self:removePad(self.rig) buttons()
            elseif self.open then
                if not self:near() then closeCard() buttons()
                else fitPanel(ui,workspace.CurrentCamera) end
            end
            return
        end
        if user.Character~=f.char or not f.char.Parent or not f.root.Parent or f.hum.Health<=0
            or not f.hum.Parent or not f.root.Anchored or f.hum.Sit or workspace.CurrentCamera~=f.cam
            or not self.rig.root.Parent or not ui.hud.Parent then
            finish()
            buttons()
            return
        end
        f.hum.Jump=false
        if f.shot then
            boomStep(f,self.rig,dt)
            if f.shot>=(f.wreck and 3.15 or 2.35) then finish() buttons() end
            return
        end
        readControls(f,self)
        if f.quad and not f.paused and ui.dx then
            local gain=.006*self.sensitivity
            f.targetYaw=f.targetYaw-clamp(ui.dx,-200,200)*gain
            f.targetPitch=clamp(f.targetPitch-clamp(ui.dy,-160,160)*gain,-1.34,1.34)
        end
        ui.dx,ui.dy=0,0
        -- Short substeps bound the rotation per sweep on low frame rates.
        local remaining=math.min(dt,.2)
        while remaining>.00001 do
            local step=math.min(remaining,1/40)
            remaining=remaining-step
            f.t=f.t+step
            local hit=axis(f,ui,input,step)
            if hit then
                dronePose(self.rig,f.frame,f.spin)
                impact(f,ui,hit,self.rig)
                return
            end
        end
        dronePose(self.rig,f.frame,f.spin)
        pilotView(f,ui,tr,dt)
        if f.pos.Y<workspace.FallenPartsDestroyHeight then
            finish()
            buttons()
            warnUser("Дрон покинул карту.","Outside the map.")
        end
    end
    return self
end


-- Shared cosmetic scene. Only fixed-size poses, switches and bounded events cross
-- the wire. Player characters, camera state and controls never come from the relay.
local function encodeFrame(cf)
    local x,y,z=cf:ToOrientation()
    local p=cf.Position
    local out={p.X,p.Y,p.Z,x,y,z}
    for i=1,6 do out[i]=math.floor(out[i]*1000+.5)/1000 end
    return out
end
local function decodeFrame(a)
    return CF(a[1],a[2],a[3])*CFrame.fromOrientation(a[4],a[5],a[6])
end
local function glassState(r,mask,b)
    if not mask or r.glass==mask or r.hit then return end
    r.glass=mask
    for _,p in ipairs(r.root:GetDescendants()) do
        local name=p.Name
        if name=="Windscreen" or name=="Side glass" or name=="Quarter glass" then
            local bit=name=="Windscreen" and 1 or r.base:PointToObjectSpace(p.Position).X>0 and 2 or 4
            if math.floor(mask/bit)%2==1 and p.Transparency~=1 then
                p.Transparency=1
                if b then b:shatter(p) end
            end
        end
    end
end
-- Three independent four-bit counters survive parking and late joins.
-- Severed wing tips are removed from both the render and the swept hull.
local function airframe(r,wear,battle)
    if not wear or r.wear==wear or r.hit then return end
    r.wear=wear
    local left,right,motor=wear%16,math.floor(wear/16)%16,math.floor(wear/256)
    r.power=1-.043*motor
    r.bankLoss=(right-left)*.035
    local base=r.lastBody or r.body.WorldPivot
    local scale=r.scale
    local port,starboard=left>=6,right>=6
    r.boxes={planeBoxes[1],planeBoxes[4]}
    for i=2,3 do
        local box=planeBoxes[i]
        local lo=port and -1.32 or -box[2].X
        local hi=starboard and 1.32 or box[2].X
        table.insert(r.boxes,{box[1]+V((hi+lo)/2,0,0),V((hi-lo)/2,box[2].Y,box[2].Z)})
    end
    for _,p in ipairs(r.body:GetDescendants()) do
        if p:IsA("BasePart") then
            local at=base:ToObjectSpace(p.CFrame)
            local pos=at.Position/scale
            local q=pos.X<0 and -1 or 1
            local damage=q<0 and left or right
            if p.Name=="Plank" then
                r.boards=r.boards or {}
                local board=r.boards[p] or {at=at,width=p.Size.X}
                r.boards[p]=board
                local half=board.width*.5
                local lo=port and -1.32*scale or -half
                local hi=starboard and 1.32*scale or half
                if battle then
                    for _,side in ipairs(sides) do
                        if (side<0 and port and not r.port) or (side>0 and starboard and not r.starboard) then
                            local splinter=piece(r.root,"Wing debris",p.Color,base*board.at*CF(side*(half+1.32*scale)/2,0,0),
                                V(half-1.32*scale,p.Size.Y,p.Size.Z),material.Wood)
                            battle:fall(splinter,base.RightVector*side*8+UP*6,side+4)
                        end
                    end
                end
                p.Size=V(hi-lo,p.Size.Y,p.Size.Z)
                p.CFrame=base*board.at*CF((lo+hi)/2,0,0)
                if math.max(left,right)>2 then p.Color=rgb(132,92,55) end
            elseif abs(pos.X)>1.30 and damage>=6 then
                p.Transparency=1
                local trail=p:FindFirstChildOfClass("Trail")
                if trail then trail.Enabled=false end
            elseif motor>=4 and pos.Z< -1.84 then
                p.Color=rgb(68,53,43)
            end
        end
    end
    r.port,r.starboard=port,starboard
    if motor>=4 and not r.smoke then
        local part=r.body:FindFirstChild("Motor")
        if part then r.smoke=make("Smoke",part,{Size=1.6,Opacity=.28,RiseVelocity=3,Color=rgb(55,51,48)}) end
    end
end
local function vehiclePacket(r,m)
    if not r then return end
    return {i=r.id,glass=r.glass,wear=r.wear,f=encodeFrame(r.base),h=r.hit,h2=r.hit2,g=m and m.rig~=nil or false,
        t={m and m.pitch or 0,m and m.roll or 0,m and m.steer or 0}}
end
local function networkScene(api,user,scene,audio,tr,label,getState,onHit)
    local http=game:GetService("HttpService")
    local players=game:GetService("Players")
    local uid=tostring(user.UserId)
    local host=type(api.Garage)=="table" and api.Garage or nil
    local room=host and host.Room or (tostring(game.PlaceId)..":"..tostring(game.JobId))
    local peers=scene.peers
    local net={seq=scene.syncSeq or 0,next=0,retry=0,last=-100,backoff=.25}
    local skipEvent=scene.last
    -- Do not publish recent local shots or replay a pre-join explosion.
    scene.battle.hits,scene.battle.impacts={},{}
    scene.battle.joinSeq=scene.battle.seq
    local function status(text,color)
        if label.Text~=text then label.Text=text label.TextColor3=color end
    end
    local url="axahub-garage-v4.moseevskihnikita0.workers.dev"
    local sid
    pcall(function() sid=http:GenerateGUID(false) end)
    if not sid then
        sid=string.gsub(string.rep("x",32),"x",function() return string.format("%x",math.random(0,15)) end)
    end
    scene.syncSid=scene.syncSid or sid
    sid=scene.syncSid
    local function remove(id)
        local p=peers[id]
        if not p then return end
        peers[id]=nil
        p.release()
        p.undress()
        scene.battle:remove(p)
        if p.chute then p.chute:Destroy() end
        dispose(p.v) dispose(p.p) dispose(p.d)
        for _,r in pairs(p.parked or {}) do dispose(r) end
    end
    -- Estimate short motion between samples, without drifting after a lost packet.
    local function sample(r,target,moving)
        local period=scene.now-(r.sampleTime or -5)
        local offset=r.target and target.Position-r.target.Position or ZERO
        if moving and period>.02 and period<.55 and offset.Magnitude<period*175 then
            -- Smooth uneven arrival intervals. Never coast through a stop or reversal.
            local v=offset/period
            if r.velocity and r.velocity:Dot(v)>0 then v=r.velocity:Lerp(v,.64) end
            r.velocity=v
            r.predict=math.min(.27,period*1.25)
        else r.velocity,r.predict=ZERO,0 end
        r.target,r.sampleTime=target,scene.now
    end
    local function aim(r)
        return r.target+r.velocity*math.min(r.predict,scene.now-r.sampleTime)
    end
    local function vehicle(peer,k,kind,s)
        local r,x=peer[k],s[k]
        local scale=({1,.85,.7,1.15})[s.z]*(kind==1 and (.395/.28) or 1)
        if r and (not x or r.id~=x.i or (not x.h and (r.scale~=scale or (kind==1 and r.paint~=s.b)))
            or (((r.hit and not x.h) or (r.hit2 and not x.h2)) and scene.now>(r.pending or 0))) then
            dispose(r)
            r,peer[k]=nil,nil
        end
        if not x then return end
        local target=decodeFrame(x.f)
        local fresh=not r
        if fresh then
            if not scene.buildCredit then peer.moreRigs=true return end
            scene.buildCredit=false
            r=newRig(kind,s.b,scale,false)
            peer[k]=r
            r.owner,r.id,r.base,r.paint=peer.uid,x.i,target,s.b
            r.root.Parent=workspace
        end
        if r.hit then
            if x.h and (not r.hit2 or x.h2) then r.pending=nil end
            if x.h2 and not r.hit2 then scene:blast(x.h2,r) end
            return
        end
        local riding=s.a==kind
        local moving=riding or x.g
        if not (moving or r.moving or fresh or x.h) and r.glass==x.glass and r.wear==x.wear and r.base==target then return end
        r.moving,r.pose=moving,x.t
        sample(r,target,moving)
        if kind==2 then
            r.pilot.Parent=riding and r.root or nil
            illuminate(r,riding,false,false)
            vortices(r,r.moving and true or false)
        else illuminate(r,riding and s.l,riding and s.br,riding and s.rv) end
        if fresh or x.h or not r.moving then
            r.base=target
            if kind==1 then wheelPose(r,target,r.spin or 0,x.t[3],x.t[1],x.t[2])
            else planePose(r,target,x.t[1],x.t[2]) end
        end
        if kind==2 then airframe(r,x.wear,not fresh and scene.battle or nil) end
        glassState(r,x.glass,not fresh and scene.battle or nil)
        if x.h then scene:blast(x.h,r,fresh) end
        if x.h2 then scene:blast(x.h2,r,fresh) end
    end
    local function fleet(p,s)
        if s.partial then return end
        p.moreFleet=false
        local old,nextSet=p.parked or {},{}
        for _,x in ipairs(s.fleet or {}) do
            local r=old[x.i]
            old[x.i]=nil
            if r and r.kind~=x.k then dispose(r) r=nil end
            if not r and not scene.buildCredit then
                p.moreFleet=true
            elseif x.k<=2 then
                local key=x.k==1 and "v" or "p"
                local holder={uid=p.uid,[key]=r}
                vehicle(holder,key,x.k,{a=0,b=s.b,z=s.z,[key]=x})
                r=holder[key]
                if not r then p.moreFleet=true end
            elseif not r then
                scene.buildCredit=false
                r=newRig(x.k,false,1,false)
                r.id,r.base=x.i,decodeFrame(x.f)
                r.rack:PivotTo(r.base)
                r.frame=r.base*(r.mount or launchMount)
                dronePose(r,r.frame,0)
                r.root.Parent=workspace
                r.led.Color=x.m==0 and mint or amber
                if x.m==2 then r.body:Destroy() r.prop:Destroy() r.spent=true end
            end
            nextSet[x.i]=r
        end
        for _,r in pairs(old) do dispose(r) end
        p.parked=nextSet
    end
    local function drone(p,s)
        local d=s.d
        if p.d and (not d or p.d.id~=d.i or p.d.kind~=d.k) then dispose(p.d) p.d=nil end
        if d then
            if not p.d then
                if not scene.buildCredit then p.moreRigs=true return end
                scene.buildCredit=false
                local r=newRig(d.k,false,1,false)
                p.d=r
                r.id,r.base=d.i,decodeFrame(d.f)
                r.rack:PivotTo(r.base)
                r.frame=r.base*(r.mount or launchMount)
                dronePose(r,r.frame,0)
                r.root.Parent=workspace
                r.led.Color=d.m==0 and mint or amber
            end
            local r=p.d
            if d.m==2 and not r.spent then
                r.body:Destroy()
                r.prop:Destroy()
                r.spent=true
            elseif d.m==1 then
                r.led.Color=amber
                sample(r,decodeFrame(d.fly),true)
                if (r.target.Position-r.frame.Position).Magnitude>30 then r.frame=r.target end
            end
        end
    end
    -- Share one construction budget across all peers. Prioritize a current
    -- driver or a flying drone, and retry missing models from the latest state.
    local function rigs(p,s,loading)
        p.moreRigs=false
        if not loading or not p.d then drone(p,s) end
        local first=s.a==2 and "p" or "v"
        local second=first=="p" and "v" or "p"
        for _,k in ipairs({first,second}) do
            if not (loading and p[k]) then
                vehicle(p,k,k=="v" and 1 or 2,s)
            end
        end
    end
    local function receivePeer(row)
        local id,s=row.uid,row.state
        if id==uid then
            if s.v and s.v.h then onHit(1,s.v) end
            if s.p and s.p.h then onHit(2,s.p) end
            for _,x in ipairs(s.fleet or {}) do if x.h then onHit(x.k,x) end end
            if row.cache then net.cache=row.cache end
            net.last=scene.now
            if net.ws then net.socketFailures=0 end
            return
        end
        local prior=peers[id]
        if not prior and (row.patch or row.same) then
            net.idle,net.next=nil,scene.now
            return
        end
        if row.same or (prior and row.rev and prior.rev==row.rev) then
            if prior and prior.rev==row.rev then prior.at=scene.now-(row.age or 0)*.001 end
            return
        end
        local player=players:GetPlayerByUserId(tonumber(id))
        if not player or player==user then remove(id) return end
        local p=peers[id]
        if not p then
            p={uid=id,player=player}
            p.mask,p.release=visibility()
            p.follow,p.undress=costume()
            peers[id]=p
        end
        p.at=scene.now-(row.age or 0)*.001
        -- A motion delta may arrive while the one-model-per-frame loader
        -- is still catching up. Keep its complete list for subsequent frames.
        local old=p.state
        if s.partial and old and old.fleet then s.fleet=old.fleet end
        if s.kit and s.kit.partial and old and old.kit then s.kit.items=old.kit.items end
        if net.ws and row.rev and (not p.rev or p.rev:sub(1,36)~=row.rev:sub(1,36)) then
            -- Acknowledge a new layout promptly, even if we are standing still.
            net.idle=nil
            scene.dirty=true
        end
        p.state,p.rev=s,row.rev
        if s.a~=0 or (s.d and s.d.m==1) or (s.kit and (s.kit.riding or s.kit.w>0)) then
            net.activeUntil=scene.now+.55
        end
        rigs(p,s)
        scene.battle:peer(p,s)
        fleet(p,s)
        local e=s.e
        if e and not prior then p.event=e.i end
        if e and p.event~=e.i then
            p.event=e.i
            if e.k==1 and not e.to then scene:blast(e.h)
            elseif e.k==2 and p.v then
                local cam=workspace.CurrentCamera
                local gain=cam and clamp(1-(cam.CFrame.Position-p.v.base.Position).Magnitude/150,0,1) or 0
                if gain>0 then audio:one("horn",gain,.94) end
            elseif e.k==3 then audio:one("launch",.34,.84) end
        end
    end
    local function receive(body)
        if net.closed then return end
        if type(body)~="string" or #body>2097152 then error("garage response") end
        local packet=http:JSONDecode(body)
        if packet.v~=4 or (packet.room and packet.room~=room) then error("garage protocol") end
        if packet.gone then remove(packet.gone) return end
        if packet.refresh then
            net.cache,net.idle,net.next=nil,nil,scene.now
            scene.dirty=true
            return
        end
        local seen={}
        for _,row in ipairs(packet.peers) do
            seen[row.uid]=true
            local ok=pcall(receivePeer,row)
            if not ok then
                net.renderError=scene.now
                remove(row.uid)
            end
        end
        if packet.full then
            for id in pairs(peers) do if not seen[id] then remove(id) end end
        end
        net.backoff,net.failed=.25,nil
    end
    local function draw(p,dt)
        if scene.buildCredit and p.moreRigs then rigs(p,p.state,true) end
        if scene.buildCredit and p.moreItems then
            p.state.kit.partial=nil
            scene.battle:peer(p,p.state,true)
        end
        if scene.buildCredit and p.moreFleet then p.state.partial=nil fleet(p,p.state) end
        local s=p.state
        local char=p.player.Character
        local root=char and char:FindFirstChild("HumanoidRootPart")
        scene.battle:draw(p,root,dt)
        scene.battle:body(p,root,dt)
        local dead=s.kit and s.kit.dead
        if root and ((s.a==1 and p.v) or (s.a==2 and p.p) or s.u or dead) then p.mask(char) else p.release() end
        if root and s.a==0 and s.u and not dead then p.follow(char) else p.undress() end
        if root and s.c then
            if not p.chute then p.chute=canopy() end
            poseCanopy(p.chute,root,scene.now)
        elseif p.chute then p.chute:Destroy() p.chute=nil end
        local alpha=1-math.exp(-dt*17)
        for _,k in ipairs({"v","p"}) do
            local r=p[k]
            if r and r.moving and not r.hit then
                local prev=r.base
                local nextFrame=prev:Lerp(aim(r),alpha)
                if (prev.Position-r.target.Position).Magnitude>38 then nextFrame=r.target end
                r.base=nextFrame
                if k=="v" then
                    r.spin=((r.spin or 0)-(nextFrame.Position-prev.Position):Dot(prev.LookVector)/(r.scale*r.radius))%(2*pi)
                    wheelPose(r,nextFrame,r.spin,r.pose[3],r.pose[1],r.pose[2])
                else
                    r.angle=(r.angle+dt*21)%(2*pi)
                    planePose(r,nextFrame,r.pose[1],r.pose[2])
                end
            end
        end
        local d=p.d
        if d and d.target and not d.spent then
            d.frame=d.frame:Lerp(aim(d),alpha)
            dronePose(d,d.frame,scene.now*(d.kind==4 and 51 or 39))
        end
    end
    local function payload(leaving)
        net.seq=net.seq+1
        scene.syncSeq=net.seq
        local m={uid=uid,sid=sid,room=room,seq=net.seq,sync=true}
        if leaving then m.leave=true else
            m.state=getState()
            if m.state.e==skipEvent then m.state.e=nil end
            if not net.relay then
                m.delta=true
                local k=m.state.kit
                if k.items then
                    m.cache=scene.battle.layout
                    if net.cache==m.cache and not (k.riding or k.mount or k.pilot) then
                        m.reuse=true
                        k.items=nil
                    end
                end
                local known={}
                for id,p in pairs(peers) do if p.rev then known[id]=p.rev end end
                if next(known) then m.known=known end
            end
            if net.ws and not (scene.moving or scene.glide or scene.chute) then
                local idle=http:JSONEncode(m.state)
                if net.idle==idle and scene.now-(net.sentAt or 0)<2.8 then return nil end
                net.idle=idle
            else net.idle=nil end
        end
        local data=http:JSONEncode(m)
        if #data>16384 and m.known then
            m.known=nil
            data=http:JSONEncode(m)
        end
        if #data>16384 and m.state and m.state.kit and m.state.kit.items then
            local kit=m.state.kit
            kit.compact=scene.battle:compact(kit.items)
            kit.items=nil
            data=http:JSONEncode(m)
        end
        return data
    end
    -- Supported hosts can provide a scoped bridge. No credentials in the addon.
    local bridge,connect,post
    pcall(function() bridge=game:GetService("ReplicatedStorage"):FindFirstChild("AXAHUB_Garage71") end)
    pcall(function() connect=WebSocket and WebSocket.connect end)
    if not connect then pcall(function() connect=websocket and websocket.connect end) end
    pcall(function() post=request end)
    if not post then pcall(function() post=http_request end) end
    if not post and type(api.Request)=="function" then post=function(opt) return api:Request(opt) end end
    if host and type(host.Open)=="function" then
        connect=function() return host:Open() end
    end
    if host and type(host.Exchange)=="function" then
        post=function(opt) return {Body=host:Exchange(opt.Body)} end
    end
    if bridge and bridge:IsA("RemoteFunction") then
        post=function(opt) return {Body=bridge:InvokeServer(opt.Body)} end
        connect=nil
        net.relay=true
        room=nil -- The experience server supplies and validates its own room.
    else
        local job=type(room)=="string" and room:match("^%d+:([a-fA-F0-9%-]+)$")
        if not connect and not post then
            status(tr("Локально   ·   нужен хаб с Garage 7.1","Local   ·   Garage 7.1 hub required"),amber)
            return
        end
        if not job or #job<25 or #job>46 or not job:find("[1-9a-fA-F]") then
            status(tr("Локально   ·   нет ID сервера","Local   ·   no server ID"),amber)
            return
        end
    end
    local function exchange(data)
        local result=post({Url="https://"..url.."/v4/sync/state",Method="POST",
            Headers={["Content-Type"]="application/json"},Body=data})
        if type(result)~="table" or type(result.Body)~="string" or
            (result.StatusCode and result.StatusCode~=200) then error("garage offline") end
        return result.Body
    end
    local function disconnect(ws)
        if ws~=net.ws then return end
        net.ws,net.cache,net.idle=nil,nil,nil
        net.socketFailures=(net.socketFailures or 0)+1
        if post and net.socketFailures>=2 then connect=nil end
        net.retry=scene.now+net.backoff
        net.backoff=math.min(12,net.backoff*2)
        net.last=-100
        if ws then pcall(function() ws:Close() end) end
    end
    local function openSocket(attempt)
        local ws=connect("wss://"..url.."/v4/sync/live?room="..room)
        if net.closed or net.busy~=attempt then ws:Close() return end
        net.ws=ws
        ws.OnMessage:Connect(function(body) if net.ws==ws then pcall(receive,body) end end)
        ws.OnClose:Connect(function() disconnect(ws) end)
        net.started,net.next,net.idle=scene.now,0,nil
    end
    function net:step(dt)
        if self.closed then return end
        local t=scene.now
        scene.buildCredit=true
        local count=0
        for id,p in pairs(peers) do
            if t-p.at>8 or not p.player.Parent then remove(id)
            elseif not pcall(draw,p,dt) then self.renderError=t remove(id)
            else count=count+1 end
        end
        if t-(self.labelAt or -1)>.25 then
            self.labelAt=t
            if t-(self.renderError or -10)<3 then
                status(tr("Не удалось показать объект игрока","Could not render a peer object"),amber)
            elseif t-self.last<5 then
                status(string.format(tr("Общий гараж   ·   %d в сети","Shared garage   ·   %d online"),count+1)
                    ..(self.relay and "   /   Roblox" or self.ws and "   /   WS" or "   /   HTTP"),mint)
            elseif self.failed or t-(self.begin or t)>5 then
                status(tr("Нет ответа   ·   повтор подключения","No response   ·   retrying"),amber)
            else
                status(tr("Подключаюсь к гаражу…","Connecting to garage…"),amber)
            end
        end
        self.begin=self.begin or t
        if self.closed then return end
        if self.busy then
            if t-self.busy<4 then return end
            -- Do not let a hung attempt block all later connections.
            self.busy=nil
            self.failed=true
            if post then connect=nil end
        end
        if self.ws and t-math.max(self.started,self.last)>7 then disconnect(self.ws) end
        if ((scene.last and scene.last.i~=self.sent) or scene.battle.seq~=self.round
            or scene.dirty or self.activity~=scene.activity()) and t>=(self.sentAt or 0)+(self.ws and .051 or self.relay and .13 or .105) and not self.failed then
            self.next=t
        end
        if not self.ws and connect and t>=self.retry then
            self.busy=t
            api:Spawn(function()
                if self.closed or self.busy~=t then return end
                local ok=pcall(openSocket,t)
                if self.closed or self.busy~=t then return end
                if not ok then disconnect(self.ws) end
                self.busy=false
            end)
        elseif t>=self.next and (self.ws or post) then
            local data=payload(false)
            if not data then self.next=t+.075 return end
            self.sent,self.sentAt,self.round=scene.last and scene.last.i,t,scene.battle.seq
            self.activity=scene.activity()
            scene.dirty=nil
            if self.ws then
                local moving=scene.glide or scene.chute or scene.moving
                self.next=t+(moving and .064 or .23)
                if not pcall(function() self.ws:Send(data) end) then disconnect(self.ws) end
            else
                -- One outstanding poll. Slow down when alone and idle.
                local moving=scene.moving or scene.glide or scene.chute or (self.activeUntil or 0)>t
                self.next=t+(moving and (self.relay and .14 or .115) or count>0 and .19 or .32)
                self.busy=t
                api:Spawn(function()
                    if self.closed or self.busy~=t then return end
                    local ok,result=pcall(exchange,data)
                    if self.closed or self.busy~=t then return end
                    if ok then ok=pcall(receive,result) end
                    if not ok then
                        self.failed=true
                        self.next=scene.now+self.backoff
                        self.backoff=math.min(12,self.backoff*2)
                    end
                    self.busy=false
                end)
            end
        end
    end
    function net:shutdown()
        if self.closed then return end
        self.closed=true
        for id in pairs(peers) do remove(id) end
        local goodbye=payload(true)
        if self.ws then
            pcall(function() self.ws:Send(goodbye) end)
            disconnect(self.ws)
        elseif post then
            -- The hub can finish a bounded leave even while cancelling addon tasks.
            if host and type(host.Leave)=="function" then host:Leave(goodbye,net.relay)
            else task.spawn(function() pcall(exchange,goodbye) end) end
        end
    end
    return net
end

-- Cosmetic equipment is assembled in local space and animated as separate groups.
local function unit(name,parent)
    return make("Model",parent,{Name=name,WorldPivot=CFrame.identity})
end
local olive,khaki,brass=rgb(72,85,58),rgb(148,145,101),rgb(206,151,64)
local function tube(root,name,col,at,len,d)
    return piece(root,name,col,at*A(0,pi/2,0),V(len,d,d),metal,Enum.PartType.Cylinder)
end
local function weapon(kind)
    local root=unit(kind==1 and "TCK_AK" or "TCK_RPG",workspace)
    local body=unit("Receiver",root)
    local mag=unit("Magazine",root)
    local wood,grain,walnut=rgb(141,71,35),rgb(184,102,51),rgb(87,43,27)
    local blue,edge,alloy=rgb(43,51,57),rgb(84,94,99),rgb(148,151,143)
    local bore,leather=rgb(15,18,19),rgb(76,53,37)
    local g={root=root,body=body,mag=mag,kind=kind}
    local function box(n,c,x,y,z,w,h,d,rot)
        local timber=c==wood or c==grain or c==walnut
        return piece(body,n,c,CF(x,y,z)*(rot or CFrame.identity),V(w,h,d),timber and material.Wood or metal)
    end
    local function pin(x,y,z,d)
        piece(body,"Rivet",edge,CF(x,y,z),V(.019,d,d),metal,Enum.PartType.Cylinder)
    end
    local function stamp(part,face,str,color)
        local plate=make("SurfaceGui",part,{Name="Stamp",Face=face,CanvasSize=Vector2.new(512,128),
            LightInfluence=.72,MaxDistance=36})
        make("TextLabel",plate,{Text=str,Font=Enum.Font.Code,Size=UDim2.fromScale(1,1),
            TextScaled=true,TextColor3=color,TextTransparency=.18,BackgroundTransparency=1})
    end
    if kind==1 then
        box("Stock",wood,0,-.045,.79,.18,.23,.69,A(.09,0,0))
        box("Pad",black,0,-.08,1.14,.20,.27,.055)
        box("Receiver",blue,0,0,.002,.21,.234,.99)
        tube(body,"Cover",blue,CF(0,.084,.013),.96,.204)
        box("Grip",wood,0,-.273,.322,.16,.391,.181,A(-.28,0,0))
        box("Guard",steel,0,-.192,.134,.047,.044,.213)
        box("Trigger",black,0,-.143,.133,.04,.113,.029,A(.3,0,0))
        tube(body,"Barrel",dark,CF(0,.015,-.976),1.2,.093)
        tube(body,"Brake",steel,CF(0,.015,-1.59),.194,.126)
        box("Forearm",wood,0,-.028,-.687,.235,.195,.477)
        tube(body,"Upper handguard",wood,CF(0,.099,-.67),.39,.14)
        tube(body,"Gas tube",steel,CF(0,.094,-.95),.39,.063)
        tube(body,"Bore",bore,CF(0,.015,-1.685),.012,.077)
        for i=0,2 do
            tube(body,"Brake channel",bore,CF(0,.015,-1.53-.049*i),.019,.13)
            tube(body,"Cover seam",edge,CF(0,.084,.23-i*.26),.018,.212)
        end
        for _,z in ipairs({-.48,-.903,-1.087,-1.423}) do
            tube(body,"Retainer",blue,CF(0,.017,z),.066,z>-.98 and .232 or .134)
        end
        box("Gas block",blue,0,.082,-1.09,.117,.149,.124,A(-.29,0,0))
        box("Front sight",blue,0,.104,-1.414,.086,.165,.074)
        box("Post",bore,0,.214,-1.414,.019,.07,.031)
        box("Rear leaf",edge,0,.185,-.366,.116,.048,.193,A(.06,0,0))
        box("Scope rail",bore,0,.20,.04,.176,.052,.53)
        for i=0,8 do box("Rail tooth",edge,0,.235,.266-i*.056,.192,.023,.032) end
        -- The ocular rim is hollow. The tube and distant glass are replaced
        -- by the magnified camera view once the eye reaches the exit pupil.
        g.eye=CF(0,.402,.34)
        g.aperture=.15
        tube(body,"2x scope",blue,CF(0,.402,.021),.596,.232)
        for _,q in ipairs(sides) do
            tube(body,"Locking collar",bore,CF(0,.402,.236*q),.092,.299)
            tube(body,"Brass trim",brass,CF(0,.402,.275*q),.014,.303)
            box("Mount",blue,0,.278,.154*q,.204,.085,.084)
            box("Clamp",edge,q*.116,.287,.154*q,.036,.093,.083)
            tube(body,"Coated lens",rgb(35,90,98),CF(0,.402,.291*q),.019,.243).Reflectance=.32
            box("Sight ear",blue,.047*q,.214,-1.414,.022,.103,.057,A(0,0,-.17*q))
            box("Handguard groove",walnut,.117*q,-.046,-.682,.016,.034,.318)
            box("Laminate",grain,.116*q,-.097,-.675,.015,.013,.356,A(.025,0,0))
            box("Stock cheek",wood,.079*q,.008,.804,.034,.106,.445,A(.09,0,0))
            for i=0,3 do
                box("Vent",bore,.117*q,.03,-.546-i*.086,.014,.052,.044)
                pin(.108*q,.023,.34-i*.16,.038)
                box("Stock grain",i%2==0 and walnut or grain,q*.093,-.012-i*.039,.78+.02*i,
                    .012,.012,.48-.058*i,A(.073+.02*i,0,0))
                box("Grip checkering",walnut,.08*q,-.229-i*.046,.309+i*.013,.012,.016,.152,A(-.27,0,0))
            end
            box("Stamped dimple",bore,.106*q,-.051,-.203,.017,.064,.19)
            box("Dimple edge",edge,.112*q,-.071,-.203,.016,.013,.154)
            box("Stock tang",blue,q*.097,-.015,.519,.019,.113,.132)
            pin(.109*q,-.012,.533,.036)
        end
        for i=0,23 do
            local at=g.eye*A(0,0,i*pi/12)*CF(0,g.aperture+.017,-.027)
            piece(body,"Eyecup",i%3==0 and blue or bore,at,V(.049,.034,.082),material.Rubber)
        end
        piece(body,"Elevation dial",black,CF(0,.542,0)*A(0,0,pi/2),V(.083,.155,.155),metal,Enum.PartType.Cylinder)
        for i=-3,3 do
            box("Dial index",alloy,i*.017,.55,.076,.01,i==0 and .044 or .021,.012)
        end
        box("Ejection port",bore,.107,.068,-.073,.022,.082,.461)
        box("Bolt carrier",edge,.115,.066,-.176,.025,.065,.187)
        box("Selector",blue,.129,-.017,.136,.032,.043,.387,A(-.14,0,0))
        box("Selector tab",alloy,.145,-.038,-.045,.04,.026,.067)
        box("Bolt",steel,.158,.061,-.099,.19,.04,.074)
        box("Guard front",steel,0,-.148,.035,.048,.107,.041,A(-.32,0,0))
        box("Catch",blue,0,-.15,-.027,.073,.118,.043,A(.24,0,0))
        box("Heel",bore,0,-.461,.376,.174,.046,.2,A(-.28,0,0))
        stamp(box("Serial plate",blue,-.111,.044,.175,.013,.067,.267),Enum.NormalId.Left,"ЛТ  0476",alloy)
        for i=0,5 do
            local at=CF(0,-.161-i*.089,-.185-i*i*.0065)*A(.136*i,0,0)
            piece(mag,"Curved magazine",i==5 and bore or blue,at,V(.159,.113,.256),metal)
            for _,q in ipairs(sides) do
                for j=-1,1 do
                    piece(mag,"Pressed rib",j==0 and edge or dark,at*CF(.082*q,0,.082*j),V(.015,.108,.028),metal)
                end
            end
            if i==5 then piece(mag,"Floor plate",edge,at*CF(0,-.055,0),V(.186,.042,.286),metal) end
        end
    else
        local enamel,shade,rim=rgb(88,103,63),rgb(50,63,42),rgb(153,154,102)
        tube(body,"Launcher",shade,CF(0,0,.22),2.73,.26)
        tube(body,"Heat shield",wood,CF(0,0,.58),1.055,.287).Material=material.Wood
        for i=0,11 do
            piece(body,"Varnished slat",i%3==0 and walnut or grain,A(0,0,i*pi/6)*CF(0,.143,.58),
                V(.023,.014,1.02),material.Wood)
        end
        for i=0,4 do
            tube(body,"Exhaust flare",i==4 and edge or blue,CF(0,0,1.306+.102*i),.116,.284+.052*i)
        end
        tube(body,"Exhaust throat",bore,CF(0,0,1.774),.024,.417)
        for _,z in ipairs({-1.144,-1.04,-.79,-.205,.067,.509,1.079,1.267}) do
            tube(body,"Band",blue,CF(0,0,z),.058,.326)
            tube(body,"Worn edge",edge,CF(0,0,z-.03),.013,.327)
        end
        box("Trigger group",blue,0,-.147,-.687,.154,.156,.512)
        box("Guard",edge,0,-.305,-.891,.048,.052,.223)
        box("Guard brace",blue,0,-.238,-.986,.049,.17,.047,A(.23,0,0))
        box("Trigger",bore,0,-.23,-.879,.033,.128,.03,A(.24,0,0))
        for _,z in ipairs({-.17,-.76}) do
            box("Handle",leather,0,-.29,z,.144,.364,.16,A(-.16,0,0))
            box("Pommel",blue,0,-.463,z+.032,.161,.049,.191,A(-.16,0,0))
            for _,q in ipairs(sides) do
                pin(.078*q,-.191,z-.01,.041)
                for i=0,4 do box("Grip rib",bore,q*.072,-.237-.041*i,z+.007*i,.014,.017,.141,A(-.16,0,0)) end
            end
        end
        box("Sight mount",blue,-.134,.144,-.118,.103,.312,.301)
        tube(body,"Optic",shade,CF(-.177,.299,-.104),.542,.213)
        for _,q in ipairs(sides) do
            tube(body,"Optic rim",black,CF(-.177,.299,-.104+.25*q),.099,.256)
            tube(body,"Optic glass",rgb(49,106,120),CF(-.177,.299,-.104+.303*q),.015,.19).Reflectance=.4
            box("Sight fork",edge,.056*q,.219,-1.071,.021,.184,.058)
            for _,z in ipairs({.074,1.073}) do pin(q*.163,0,z,.058) end
        end
        box("Sight blade",bore,0,.188,-1.071,.018,.137,.03)
        box("Ladder",blue,0,.191,-.578,.089,.148,.06)
        for i=0,3 do box("Graduation",rim,0,.152+i*.032,-.544,.047,.012,.013) end
        stamp(box("Batch plate",shade,.131,0,-.447,.018,.082,.332),Enum.NormalId.Right,"РПГ   •   07",rim)
        for i,d in ipairs({.18,.19,.22,.295,.367,.429,.472,.49,.489,.47,.436,.389,.325,.247,.165,.102,.069}) do
            local part=tube(mag,"Round",i>=16 and brass or i<4 and shade or enamel,CF(0,0,-1.107-i*.062),.067,d)
            if i==7 or i==11 then tube(mag,"Painted band",khaki,part.CFrame*A(0,-pi/2,0),.026,d+.006) end
        end
        tube(mag,"Crimp",edge,CF(0,0,-1.281),.042,.239)
        tube(mag,"Fuse cap",alloy,CF(0,0,-2.187),.024,.071)
        for i=0,7 do
            piece(mag,"Inspection mark",rim,A(0,0,i*pi/4)*CF(0,.246,-1.638),V(.024,.012,.067),smooth)
        end
    end
    for _,q in ipairs(sides) do
        box("Glove",olive,q*.082,-.166,q>0 and (kind==1 and .34 or -.17) or -.734,.211,.184,.236)
    end
    do
        -- A separate foreground rig keeps sleeves out of the third-person model.
        g.arms=unit("First person",root)
        for _,q in ipairs(sides) do
            local palm=V(.082*q,-.19,q>0 and (kind==1 and .34 or -.17) or -.734)
            local wrist=palm+V(q*.06,-.07,.15)
            local elbow=V(q*.63,-.69,kind==1 and 1.08 or .91)
            rod(g.arms,"Sleeve",olive,wrist,elbow,.31,.32)
            rod(g.arms,"Cuff",dark,wrist,wrist:Lerp(elbow,.24),.32,.33)
            for i=0,3 do
                piece(g.arms,"Knuckle",leather,CF(palm+V(.066*q,-.041*i,.069-i*.046)),V(.071,.038,.051),material.Fabric)
                piece(g.arms,"Glove",dark,CF(palm+V(-.065*q,-.037*i,.052-i*.046)),V(.16,.047,.048))
            end
        end
        if g.eye then
            -- The objective image replaces the foreground assembly while
            -- looking through the glass. Keep only the physical eyecup.
            g.tunnel={}
            for _,p in ipairs(body:GetChildren()) do
                if p.Name~="Eyecup" then g.tunnel[#g.tunnel+1]=p end
            end
            for _,group in ipairs({mag,g.arms}) do
                for _,p in ipairs(group:GetChildren()) do g.tunnel[#g.tunnel+1]=p end
            end
        end
        g.bolt=body:FindFirstChild("Bolt")
    end
    return g
end
local function weaponPose(g,frame,reload,kick,close,ads)
    local arc=math.sin(reload*pi)
    local magOut=math.sin(pi*clamp((reload-.12)/.61,0,1))^1.4
    local pivot=CF(0,-.245,g.kind==1 and .322 or -.17)
    -- Recoil moves the camera itself in ADS. A second rotation around the
    -- wrist would move the sight away from the screen-space ray.
    local scoped=g.eye and close and ads==1
    if g.tunnel and scoped~=g.scoped then
        for _,p in ipairs(g.tunnel) do p.LocalTransparencyModifier=scoped and 1 or 0 end
        g.scoped=scoped
    end
    local cycle=kick
    if scoped then kick=0 end
    local at=frame*pivot*CF(0,0,close and kick*.225 or 0)*A(kick*(g.kind==1 and .112 or .061)-arc*.18,arc*.24,-arc*.57+kick*.017)*pivot:Inverse()
    if g.arms then
        if close then
            if not g.arms.Parent then g.arms.Parent=g.root end
            g.arms:PivotTo(at*CF(0,-.045*magOut,.06*magOut))
        elseif g.arms.Parent then g.arms.Parent=nil end
    end
    g.body:PivotTo(at)
    g.muzzle=at*V(0,g.kind==1 and .015 or 0,g.kind==1 and -1.687 or -2.199)
    if g.bolt then g.bolt.CFrame=at*CF(.158,.061,-.099+.31*cycle+.22*math.max(0,1-abs(reload-.84)*12)) end
    if g.kind==2 then
        local hidden=reload>0 and reload<.57 or g.empty
        if g.hidden~=hidden then
            g.hidden=hidden
            for _,p in ipairs(g.mag:GetChildren()) do p.Transparency=hidden and 1 or 0 end
        end
    end
    g.mag:PivotTo(at*CF(-.24*magOut,-magOut*.76,g.kind==1 and .18*magOut or -arc*1.1)*A(.55*magOut,0,.21*magOut))
end
local function turret(base,auto)
    local root=unit("TCK_Turret",workspace)
    local head=unit("Twin mount",root)
    tube(root,"Column",olive,base*CF(0,1.41,0)*A(pi/2,0,0),2.82,.462)
    for i=0,3 do
        local axis=base*A(0,pi*.5*i+.74,0)
        piece(root,"Outrigger",olive,axis*CF(0,.43,1.41)*A(.26,0,0),V(.31,.28,2.96),metal)
        piece(root,"Foot",black,axis*CF(0,.102,2.71),V(.64,.204,.69),metal)
        tube(root,"Collar",steel,base*CF(0,.73+i*.59,0)*A(pi/2,0,0),.11,.528)
    end
    piece(head,"Breech",dark,CF(0,0,.21),V(1.63,.69,1.63),metal)
    for _,q in ipairs(sides) do
        local x=.539*q
        tube(head,"Cannon",steel,CF(x,.138,-2.49),4.32,.185)
        tube(head,"Jacket",black,CF(x,.138,-1.22),1.62,.33)
        tube(head,"Muzzle",dark,CF(x,.138,-4.59),.36,.271)
        for i=1,7 do tube(head,"Rib",steel,CF(x,.138,-.59-i*.17),.058,.37) end
        piece(head,"Box",olive,CF(q*1.147,-.099,.26),V(.618,.919,1.301),metal)
        piece(head,"Lid",khaki,CF(q*1.147,.361,.26),V(.652,.092,1.351),metal)
        piece(head,"Handle",black,CF(x,0,1.186),V(.142,.655,.14))
        for i=0,4 do tube(head,"Belt",brass,CF(x+q*i*.11,.451,.04),.482,.099) end
    end
    head:PivotTo(base*CF(0,3,0))
    local r={base=base,head=head,root=root,scale=1,dir=base.LookVector,
        boxes={{V(0,1.4,0),V(.5,1.4,.5)},{V(0,3,0),V(1.45,.64,1.1)}}}
    if auto then
        root.Name="TCK_Radar"
        r.radar=unit("Scanner",root)
        rod(root,"Mast",olive,base*V(0,0,2.4),base*V(0,5.25,2.4),.15,.15)
        piece(r.radar,"Antenna",olive,CF(),V(2.1,.84,.21),metal)
        for i=-4,4 do
            piece(r.radar,"Array",steel,CF(i*.224,0,-.126),V(.13,.74,.07),metal)
        end
        r.lamp=piece(r.radar,"Tracking",mint,CF(0,.49,0),V(.14,.14,.14),neon)
        r.radar:PivotTo(base*CF(0,5.3,2.4))
        r.boxes[3]={V(0,4.9,2.4),V(1,.87,.58)}
    else
        r.seat=unit("Operator",root)
        piece(r.seat,"Seat",olive,CF(0,1.63,2.1),V(1.75,.24,1.48),metal)
        piece(r.seat,"Cushion",black,CF(0,1.8,2.1),V(1.54,.18,1.36))
        piece(r.seat,"Backrest",olive,CF(0,2.18,2.82),V(1.58,1.02,.14),metal)
        rod(r.seat,"Bracket",steel,V(0,1.26,0),V(0,1.55,2.24),.32,.19)
        r.seat:PivotTo(base)
    end
    return r

end
local function pitbike()
    local root=unit("TCK_Pitbike",workspace)
    local body=unit("Enduro",root)
    local fork=unit("Steering",root)
    local wheels={}
    for _,q in ipairs(sides) do
        local w=unit("Wheel",root)
        wheels[q]=w
        for _,d in ipairs({{.36,1.58,black},{.375,1.29,steel},{.39,1.146,dark},{.41,.481,chrome},{.44,.253,black}}) do
            piece(w,"Rim",d[3],CF(),V(d[1],d[2],d[2]),metal,Enum.PartType.Cylinder)
        end
        for i=0,15 do
            local a=A(i*pi/8,0,0)
            piece(w,"Knobby",rubber,a*CF(0,.819,0),V(.376,.105,.174))
            for _,j in ipairs(sides) do
                piece(w,"Spoke",steel,a*CF(j*.197,.39,0),V(.021,.444,.03),metal)
            end
        end
        rod(fork,"Fork",chrome,V(.256*q,.86,-1.66),V(.256*q,2.6,-1.09),.125,.129)
        rod(body,"Swingarm",olive,V(.255*q,.86,1.66),V(.255*q,1.246,-.613),.145,.192)
        rod(body,"Down tube",olive,V(.251*q,1.064,.54),V(.251*q,2.226,-.937),.115,.123)
        rod(fork,"Bar",steel,V(0,2.63,-1.09),V(q*.868,2.838,-.866),.093,.093)
        piece(fork,"Grip",black,CF(q*.864,2.84,-.873),V(.33,.125,.129))
        piece(body,"Peg",steel,CF(q*.46,1.15,.237),V(.348,.135,.302),metal)
        piece(body,"Saddlebag",olive,CF(q*.393,1.975,1.094),V(.29,.57,.829))
        piece(body,"Buckle",black,CF(q*.55,1.98,1.11),V(.034,.536,.081))
    end
    for i=0,4 do piece(body,"Fin",steel,CF(0,1.158+i*.119,-.19),V(.623,.079,.702),metal) end
    tube(body,"Pipe",dark,CF(.32,1.83,1.38)*A(-.21,0,0),1.225,.205)
    piece(body,"Tank",olive,CF(0,2.13,-.51)*A(.19,0,0),V(.728,.71,1.31),metal)
    piece(body,"Saddle",black,CF(0,2.26,.775),V(.629,.193,1.656))
    piece(fork,"Front fender",olive,CF(0,1.981,-1.66),V(.499,.121,1.401))
    piece(fork,"Plate",khaki,CF(0,2.353,-1.318)*A(.31,0,0),V(.634,.649,.113))
    local lamp=tube(fork,"Headlight",chrome,CF(0,2.35,-1.41),.157,.399)
    local light=make("SpotLight",lamp,{Face=Enum.NormalId.Right,Range=31,Angle=67,Brightness=2,Enabled=false})
    local tail=piece(body,"Stop",red,CF(0,2.18,1.632),V(.386,.117,.103),smooth)
    for _,q in ipairs(sides) do
        rod(fork,"Lever",chrome,V(.78*q,2.85,-.95),V(1.02*q,2.82,-1.03),.028,.04)
        piece(body,"Side plate",khaki,CF(.34*q,2.02,.31)*A(0,0,.1*q),V(.09,.46,.74))
    end
    return {root=root,body=body,wheels=wheels,fork=fork,lamp=lamp,light=light,tail=tail,spin=0,scale=1,
        boxes={{V(0,1.81,0),V(.53,.69,1.55)},{V(0,2.74,-1),V(1,.17,.26)},
            {V(0,.86,-1.66),V(.26,.86,.86)},{V(0,.86,1.66),V(.26,.86,.86)}}}
end
local function bikePose(b,frame,turn,ridden)
    if b.light.Enabled~=(ridden==true) then
        b.light.Enabled=ridden==true
        b.lamp.Color=ridden and bulb or chrome
        b.lamp.Material=ridden and neon or smooth
        b.tail.Material=ridden and neon or smooth
    end
    if b.prev then
        b.spin=(b.spin-(frame.Position-b.prev):Dot(frame.LookVector)/.86)%(2*pi)
    end
    b.prev,b.base,b.turn=frame.Position,frame,turn or 0
    local pivot=CF(0,.86,-1.66)
    local steering=frame*pivot*A(0,b.turn,0)*pivot:Inverse()
    b.body:PivotTo(frame)
    b.fork:PivotTo(steering)
    for q,w in pairs(b.wheels) do
        w:PivotTo((q<0 and steering or frame)*CF(0,.86,1.66*q)*A(b.spin,0,0))
    end
end

-- Stable indices let late arrivals rebuild just the missing sections.
local function structure(k,base,id,alt,legacy,previous)
    local tower=k=="flats"
    local house=k=="house" or tower
    local block=k=="block" or k=="slab"
    local dense=not legacy and not previous and id~=0
    local root=unit(house and "TCK_Blockhouse" or block and "TCK_"..k or "TCK_Net",workspace)
    local r={root=root,base=base,id=id,alt=alt,parts={},lost={},slot=k,boxes={},scale=1}
    local function tile(name,color,x,y,z,w,h,d,mat)
        local pos=V(x,y,z)
        local p=piece(root,name,color,base*CF(pos),V(w,h,d),mat or material.Concrete)
        local i=#r.parts+1
        r.parts[i]=p
        r.boxes[i]={pos,p.Size*.5}
        if house or block or k=="wall" then p.CanCollide=true p.CanQuery=true end
        if name=="Window" then p.Transparency=.52 end
        return p
    end
    local function panel(name,color,x,y,z,w,h,d,mat)
        if legacy or id==0 or not (house or block) or name=="Door" then return tile(name,color,x,y,z,w,h,d,mat) end
        local flat=h<=w and h<=d
        local nx,ny,nz=(flat or w>=d) and 2 or 1,flat and 1 or 2,(flat or w<d) and 2 or 1
        -- Preserve the 7.3/7.4 index order on older replicas. Split the
        -- longer in-plane axis once more for the two original houses.
        if dense and (not tower or name=="Brick" or name=="Window") then
            if w>=d then nx=nx*2 else nz=nz*2 end
        end
        local last
        for a=1,nx do for b=1,ny do for c=1,nz do
            last=tile(name,color,x+w*((a-.5)/nx-.5),y+h*((b-.5)/ny-.5),z+d*((c-.5)/nz-.5),w/nx,h/ny,d/nz,mat)
        end end end
        return last
    end
    if block then
        local flat=k=="slab"
        panel(flat and "Slab" or "Brick",flat and rgb(126,112,96) or rgb(179,165,144),0,flat and .23 or 1.5,0,
            2.995,flat and .46 or 2.995,flat and 2.995 or 1.18)
    elseif tower then
        -- Five through landings. The stair flights reverse at each landing.
        local chalk,band,timber=rgb(194,186,165),rgb(104,123,128),rgb(111,78,59)
        for floor=0,4 do
            local y=floor*9
            for row=1,3 do
                local cy=y+.27+(row-.5)*3
                for _,q in ipairs(sides) do
                    for i=-3,3 do
                        local win=row==2 and abs(i)==2
                        if not (floor==0 and q>0 and i==0 and row<3) then
                            panel(win and "Window" or "Brick",win and sky or row==3 and band or chalk,
                                i*3,cy,q*8.46,2.995,2.995,1.08,win and material.Glass)
                        end
                    end
                    for i=-2,2 do
                        local win=row==2 and abs(i)==1
                        panel(win and "Window" or "Brick",win and sky or row==3 and band or chalk,
                            q*9.96,cy,i*3.16,1.08,2.995,3.15,win and material.Glass)
                    end
                end
                for i=-2,2 do
                    if row==3 or abs(i)>1 then
                        panel("Partition",chalk,-1.5,cy,i*3.16,1.08,2.995,3.15)
                    end
                end
            end
            if floor<4 then
                local q=floor%2==0 and 1 or -1
                local x=q>0 and 6 or 3
                for i=1,15 do
                    panel("Step",steel,x,y+.27+.6*i-.3,q*(6.4-i*.8),2.99,.6,.82)
                end
            end
        end
        for level=0,5 do
            for x=-3,3 do for z=0,5 do
                local stairs=level>0 and level<5 and x==(level%2==1 and 2 or 1) and z>0 and z<5
                if not stairs and not (level==5 and x==-2 and z==1) then
                    panel(level==0 and "Floor" or level==5 and "Roof" or "Slab",level==5 and steel or rgb(142,133,117),
                        x*3,level*9+.04,(z-2.5)*3,2.999,.46,2.999)
                end
            end end
        end
        r.hinge=base*CF(-1.5,3.27,8.46)
        panel("Door",timber,0,3.27,8.46,2.98,5.98,.24,material.Wood)
        r.door=#r.parts
        r.handle=piece(root,"Latch",brass,base*CF(1.14,3.18,8.46),V(.18,.18,.55),metal)
    elseif k=="wall" then -- old peers only
        root.Name="TCK_Masonry"
        for y=0,11 do
            for j=0,7+y%2 do
                local x1=math.max(-6,-6+j*1.5-y%2*.75)
                local x2=math.min(6,-6+(j+1)*1.5-y%2*.75)
                local n=(y*5+j*3)%7
                tile("Brick",rgb(137+n*5,71+n*4,51+n*3),(x1+x2)*.5,.3+y*.6,0,x2-x1-.018,.585,1.03,material.Brick)
            end
        end
    elseif house and alt then
        -- A single-storey cottage with a tiled, stepped gable and a porch.
        local brick,wood,tile=rgb(162,95,71),rgb(102,68,44),rgb(65,79,91)
        for _,q in ipairs(sides) do
            for row=1,3 do
                for i=-3,3 do
                    if q<0 or i~=0 or row==3 then
                        local win=row==2 and abs(i)==2
                        local part=panel(win and "Window" or "Brick",win and sky or brick,
                            i*3,.27+(row-.5)*3,q*8.46,2.995,2.995,1.08,win and material.Glass)
                        if win then part.Transparency=.52 end
                    end
                end
                for i=-2,2 do
                    local win=row==2 and abs(i)==1
                    local part=panel(win and "Window" or "Brick",win and sky or brick,
                        q*9.96,.27+(row-.5)*3,i*3.16,1.08,2.995,3.15,win and material.Glass)
                    if win then part.Transparency=.52 end
                end
            end
            for x=-3,3 do
                panel("Trim",wood,3*x,8.85,q*9.04,2.99,.64,.14,material.Wood)
                local rise=3-abs(x)
                if rise>0 then panel("Gable",wood,x*3,9.25+rise*.45,q*8.46,2.99,rise*.9,1.08) end
            end
            panel("Post",wood,3.15*q,3.54,11,.33,7.08,.33,material.Wood)
        end
        for i=-3,3 do
            for j=0,5 do
                panel("Floor",wood,i*3,.04,(j-2.5)*3,2.999,.46,2.999,material.Wood)
                if legacy or i~=-2 or j~=1 then panel("Roof",tile,i*3.14,9.65+(3-abs(i))*.9,(j-2.5)*3.25,3.14,.91,3.25,metal) end
            end
            if abs(i)<=1 then panel("Porch",tile,i*2.35,7.18,10.55,2.35,.25,3.12) end
        end
        for row=1,3 do
            for i=-3,3 do
                if row==3 or abs(i)>1 then
                    panel("Partition",wood,i*2.68,.27+(row-.5)*3,-1.7,2.67,2.99,1.12,material.Wood)
                end
            end
        end
        r.hinge=base*CF(-1.5,3.27,8.46)
        panel("Door",wood,0,3.27,8.46,2.98,5.98,.24,material.Wood)
        r.door=#r.parts
        r.handle=piece(root,"Latch",brass,base*CF(1.14,3.18,8.46),V(.18,.18,.55),metal)
    elseif house then
        local stone={rgb(179,165,144),rgb(167,152,133),rgb(194,181,160)}
        local timber=rgb(115,74,45)
        -- 33 x 27, two 9-stud storeys. All rooms have a 4+ stud passage.
        for row=1,6 do
            local y=(row-.5)*3+.27
            for _,q in ipairs(sides) do
                for i=-5,5 do
                    local window=(row==2 or row==5) and (abs(i)==3 or i==0)
                    if not (q==1 and row<=2 and i==0) then
                        local p=panel(window and "Window" or "Brick",window and sky or stone[(row+abs(i))%3+1],
                            i*3,y,q*12.91,2.995,2.995,1.18,window and material.Glass)
                        if window then p.Transparency=.52 end
                    end
                end
                for i=-4,4 do
                    local window=(row==2 or row==5) and abs(i)==2
                    local p=panel(window and "Window" or "Brick",window and sky or stone[(row+i+3)%3+1],
                        q*15.91,y,i*2.74,1.18,2.995,2.73,window and material.Glass)
                    if window then p.Transparency=.52 end
                end
            end
        end
        -- Stairwell on the right, with a landing at the far end.
        for level=0,2 do
            for x=0,7 do
                for z=0,6 do
                    if (legacy or level~=2 or x~=1 or z~=1) and (level~=1 or x<6 or z==0 or z==6) then
                        panel(level==0 and "Floor" or level==2 and "Roof" or "Slab",
                            level==2 and steel or rgb(126+(x+z)%2*5,112,96),
                            (x-3.5)*4.125,level*9+.04,(z-3)*27/7,4.123,.46,27/7-.003)
                    end
                end
            end
        end
        for i=1,15 do panel("Step",steel,11.94,.27+.6*i-(legacy and .17 or .3),9.3-i*1.22,5.03,legacy and .34 or .6,1.24) end
        for floor=0,1 do
            for row=1,3 do
                local y=floor*9+.27+(row-.5)*3
                for _,q in ipairs(sides) do
                    for i=-4,4 do
                        if row==3 or (i~=-3 and i~=-2 and i~=2 and i~=3) then
                            panel("Partition",stone[2+floor],q*5.25,y,i*2.73,1.18,2.99,2.72)
                        end
                    end
                end
                for i=0,3 do
                    panel("Partition",stone[1],-14.14+i*2.38,y,0,2.37,2.99,1.18)
                end
            end
        end
        for _,q in ipairs(sides) do
            for i=-5,5 do
                panel("Coping",dark,i*3,18.64,12.9*q,2.99,.64,1.2)
                panel("Lintel",timber,i*3,9.02,13.55*q,2.99,.55,.16)
            end
        end
        for _,q in ipairs(sides) do
            for i=-4,4 do panel("Coping",dark,15.92*q,18.64,i*2.74,1.18,.64,2.73) end
            for _,y in ipairs({3.22,12.22}) do
                for _,x in ipairs({-9,9}) do
                    panel("Sill",steel,x,y,13.61*q,3.16,.19,.4)
                end
            end
        end
        for i=1,5 do
            panel("Guardrail",dark,dense and 8.22 or 8.32,9.96,(i-3)*3.85,.17,1.41,3.84,metal)
        end
        panel("Duct",steel,-6,19.1,-3,3.8,1.9,3.7)
        for i=1,5 do panel("Louvre",black,-6,18.47+i*.26,-1.13,3.32,.093,.09) end
        r.hinge=base*CF(-1.5,3.27,12.91)
        panel("Door",timber,0,3.27,12.91,2.98,5.98,.24,material.Wood)
        r.door=#r.parts
        r.handle=piece(root,"Latch",brass,base*CF(1.14,3.18,12.91),V(.18,.18,.55),metal)
    elseif dense then
        local span=5/.28
        local half=span*.5
        r.mesh=true r.strands={}
        for _,q in ipairs(sides) do
            if alt then
                for _,j in ipairs(sides) do tile("Pole",olive,q*half,4.5,j*half,.2,9,.2,metal) end
                tile("Edge",khaki,q*half,9,0,.16,.16,span,metal)
                tile("Edge",khaki,0,9,q*half,span,.16,.16,metal)
            else
                tile("Pole",olive,q*half,half,0,.18,span,.18,metal)
                tile("Edge",khaki,0,(1+q)*half,0,span,.13,.14,metal)
            end
        end
        local length=span/6
        for i=1,23 do
            local u=(i/24-.5)*span
            for j=1,6 do
                local a=(j-3.5)*length
                local tone=(i+j)%3==0 and khaki or olive
                if alt then
                    tile("Weave",tone,u,9,a,.065,.066,length,metal)
                    tile("Weave",tone,a,9.04,u,length,.066,.065,metal)
                else
                    tile("Weave",tone,u,a+half,0,.065,length,.066,metal)
                    tile("Weave",tone,a,u+half,.04,length,.066,.065,metal)
                end
                for n=#r.parts-1,#r.parts do r.strands[n]=j end
            end
        end
    elseif alt then
        local span=5/.28
        for _,q in ipairs(sides) do
            for _,t in ipairs(sides) do
                panel("Pole",olive,q*span/2,4.5,t*span/2,.2,9,.2,metal)
            end
            panel("Edge",khaki,0,9,q*span/2,span,.16,.16,metal)
            panel("Edge",khaki,q*span/2,9,0,.16,.16,span,metal)
        end
        for i=1,23 do
            panel("Weave",olive,(i/24-.5)*span,9,0,.065,.066,span,metal)
            panel("Weave",olive,0,9.04,(i/24-.5)*span,span,.066,.065,metal)
        end
    else
        local span=5/.28
        for _,q in ipairs(sides) do
            panel("Pole",olive,q*span/2,span/2,0,.18,span,.18,metal)
            panel("Edge",khaki,0,(1+q)*span/2,0,span,.13,.14,metal)
        end
        for i=1,23 do
            panel("Weave",olive,(i/24-.5)*span,span/2,0,.065,span,.066,metal)
            panel("Weave",olive,0,i*span/24,.04,span,.066,.065,metal)
        end
    end
    if house and not legacy then
        local x,y,z=alt and -6.28 or -10.3125,alt and 10.55 or 18.04,alt and -4.875 or -54/7
        if tower then x,y,z=-6,45.04,-4.5 end
        r.hatchAt=base*CF(x,y,z)
        r.hatchSize=V(alt and 3.13 or 4.11,.23,alt and 3.24 or 3.84)
        if tower then r.hatchSize=V(2.98,.23,2.98) end
        local sz=r.hatchSize
        tile("Hatch",dark,x,y,z,sz.X,sz.Y,sz.Z,metal)
        r.hatch=#r.parts
        local ladder=make("TrussPart",root,{Name="Roof ladder",Anchored=true,CanCollide=true,CanQuery=true,
            Size=V(2,alt and 10 or 8,2),CFrame=base*CF(x,tower and 40.27 or alt and 5.27 or 13.27,z-sz.Z*.5-.24),Color=steel,Material=metal})
        r.ladder=ladder
        r.boxes[#r.parts+1]={base:PointToObjectSpace(ladder.Position),ladder.Size*.5}
        r.parts[#r.parts+1]=ladder
    end
    return r
end
local function breakSections(r,pattern,scene,instant)
    for i,part in ipairs(r.parts) do
        if not r.lost[i] and pattern:sub(i,i)=="1" then
            r.lost[i]=true
            part.CanCollide=false
            part.CanQuery=false
            r.boxes[i][3]=true
            local cheap=instant or #scene.battle.fx>=64
            if r.slot=="net" then
                part.Transparency=1
                if not instant and i%2==0 and #scene.battle.fx<170 then
                    for j=1,2 do
                        local offset=part.Size*((j==1 and -.22 or .22))
                        local scrap=piece(r.root,"Torn mesh",olive,part.CFrame*CF(offset),part.Size*.45,metal)
                        scene.battle:fall(scrap,V(math.sin(i+j)*4,1+i%4,math.cos(i*j)*5),i+j*7,true)
                    end
                end
            elseif part.Name=="Window" or part.Name=="Roof ladder" then
                part.Transparency=1
                if not cheap and part.Name=="Window" then scene.battle:shatter(part) end
            elseif cheap then
                -- Bound the work on a simultaneous multi-storey collapse.
                -- A hidden fragment must not become another pile's support.
                r.rubbleCount=(r.rubbleCount or 0)+1
                if r.rubbleCount>220 or r.slot=="block" or r.slot=="slab" then
                    part.Transparency=1
                else
                    local v=r.boxes[i][1]
                    scene.battle:settle(part,r.base*V(v.X,0,v.Z))
                end
            else
                local at=part.Position
                local v=V(at.X-r.base.Position.X,0,at.Z-r.base.Position.Z)*.47+UP*(3+i%6)
                scene.battle:fall(part,v,i)
            end
        end
    end
    if r.door and r.lost[r.door] then r.handle.Transparency=1 end
    if (r.slot=="net" or r.slot=="block" or r.slot=="slab") and not pattern:sub(1,#r.parts):find("0",1,true) then r.torn=true end
    if r.strands then
        -- Bind loose ends to intact segments only. A second hit can tear
        -- those away too. Preserve the same silhouette on a late join.
        r.fray=r.fray or {}
        for i,j in pairs(r.strands) do
            for _,side in ipairs(sides) do
                local id=i*2+(side==1 and 1 or 0)
                local cut=not r.lost[i] and j+side>=1 and j+side<=6 and r.lost[i+2*side]
                if cut and not r.fray[id] then
                    local box=r.boxes[i]
                    local size=box[2]
                    local axis=size.X>1 and V(1,0,0) or size.Y>1 and UP or V(0,0,1)
                    local a=r.base*(box[1]+axis*(side*5/.28/12))
                    local d=axis*(side*(.21+.047*(i%6)))+V(.086*math.sin(i),-.36-.07*(i%5),.09*math.cos(i))
                    r.fray[id]=rod(r.root,"Loose wire",khaki,a,a+r.base:VectorToWorldSpace(d),.056,.059)
                elseif not cut and r.fray[id] then
                    r.fray[id]:Destroy() r.fray[id]=nil
                end
            end
        end
    end
    r.cut=pattern
end
-- Build a graph once using local cells. Only a path to the foundation
-- supports a fragment. A swinging door, ladder or lid cannot prop up a roof.
local function collapse(r,bits,scene)
    if r.slot~="net" or r.mesh then
        local links=r.links
        if not links then
            links={}
            local cells={}
            for i,box in ipairs(r.boxes) do
                local a,e=box[1],box[2]
                links[i]={}
                local seen={}
                for x=math.floor((a.X-e.X-.11)/3),math.floor((a.X+e.X+.11)/3) do
                    for y=math.floor((a.Y-e.Y-.11)/3),math.floor((a.Y+e.Y+.11)/3) do
                        for z=math.floor((a.Z-e.Z-.11)/3),math.floor((a.Z+e.Z+.11)/3) do
                            local key=(x*100+y)*100+z
                            local cell=cells[key] or {}
                            for _,j in ipairs(cell) do
                                if not seen[j] then
                                    seen[j]=true
                                    local other=r.boxes[j]
                                    local d=a-other[1]
                                    local m=e+other[2]
                                    local ox,oy,oz=m.X-abs(d.X),m.Y-abs(d.Y),m.Z-abs(d.Z)
                                    local faces=(ox>.025 and 1 or 0)+(oy>.025 and 1 or 0)+(oz>.025 and 1 or 0)
                                    if ox>=-.12 and oy>=-.12 and oz>=-.12 and
                                        (faces>=2 or r.mesh or r.parts[i].Name=="Step" or r.parts[j].Name=="Step"
                                         or (r.parts[i].Name=="Roof" and r.parts[j].Name=="Roof" and r.alt)) then
                                        table.insert(links[i],j)
                                        table.insert(links[j],i)
                                    end
                                end
                            end
                            cell[#cell+1]=i cells[key]=cell
                        end
                    end
                end
            end
            r.links=links
        end
        -- Load travels up a wall, then across a floor. A ladder, a stair
        -- flight, glazing or a strip of trim cannot suspend the next floor.
        local supported,queue,out={},{},{}
        local partition={Partition=true,Step=true,Guardrail=true}
        local bearing={Floor=true,Slab=true,Brick=true,Post=true,Gable=true,Roof=true,Porch=true}
        for i,box in ipairs(r.boxes) do
            local anchor=box[1].Y-box[2].Y<.1
            if r.mesh then anchor=r.parts[i].Name=="Pole" end
            if anchor and bits:sub(i,i)=="0" then supported[i]=true queue[#queue+1]=i end
        end
        local head=1
        while head<=#queue do
            local i=queue[head] head=head+1
            local source=r.parts[i].Name
            if i~=r.door and i~=r.hatch and r.parts[i]~=r.ladder then
                for _,j in ipairs(links[i]) do
                    if not supported[j] and bits:sub(j,j)=="0" then
                        local dest=r.parts[j].Name
                        local rise=r.boxes[j][1].Y-r.boxes[i][1].Y
                        local carries=r.mesh or (not bearing[dest] and not partition[dest]) or
                            (bearing[source] and rise>=-.32 and (source~="Roof" or dest=="Roof")) or
                            (partition[source] and partition[dest] and rise>=-.1)
                        if carries then supported[j]=true queue[#queue+1]=j end
                    end
                end
            end
        end
        for i=1,#r.parts do out[i]=supported[i] and "0" or "1" end
        bits=table.concat(out)
    end
    breakSections(r,bits,scene,false)
    scene.dirty=true
end
local function fracture(r,p,scene,fpv,rpg,small)
    if r.torn then return end
    local h=r.base:PointToObjectSpace(p)
    local net=r.slot=="net"
    local radius=net and (small and .43 or fpv and 1.65 or rpg and 2.45 or 3.35) or small and .24 or r.slot=="wall" and (fpv and 1 or 1.65) or fpv and 1.15 or rpg and 3.45 or 5.4
    local flags,changed={},false
    for i,box in ipairs(r.boxes) do
        local c,e=box[1],box[2]
        local x=math.max(abs(h.X-c.X)-e.X,0)
        local y=math.max(abs(h.Y-c.Y)-e.Y,0)
        local z=math.max(abs(h.Z-c.Z)-e.Z,0)
        local hit=x*x+y*y+z*z<radius*radius
        if hit and not r.lost[i] then changed=true end
        flags[i]=(hit or r.lost[i]) and "1" or "0"
    end
    if not changed then return end
    collapse(r,table.concat(flags),scene)
end

-- Animate shoulder and hip offsets on the rendered rig, restoring each joint
-- when the stance changes or an avatar leaves the shared scene.
local function stance(p,char,w,bike,dt,reload,kick,root,mounted)
    local mode=char and (bike or w>0)
    if p.joints and (not mode or p.rider~=char) then
        for joint,rest in pairs(p.joints) do
            if joint.Parent then joint.C0=rest joint.Transform=CFrame.identity end
        end
        p.joints,p.rider=nil,nil
    end
    if not mode then return end
    if not p.joints then
        p.joints,p.rider={},char
        for _,j in ipairs(char:GetDescendants()) do
            if j:IsA("Motor6D") then
                local n=j.Name
                if n:find("Shoulder") or n:find("Hip") or n:find("Knee") or n:find("Elbow") or
                    n=="RootJoint" or n=="Root" then p.joints[j]=j.C0 end
            end
        end
    end
    local bend=math.sin((reload or 0)*pi)
    local tilt=bike and math.asin(clamp(bike.LookVector.Y,-1,1)) or 0
    for joint,rest in pairs(p.joints) do
        if joint.Parent then
            local n=joint.Name
            local left=n:sub(1,1)=="L"
            local pitch,yaw,roll,lift=0,0,0,0
            if n:find("Shoulder") then
                pitch=w>0 and (left and 1.31-.7*bend or 1.15+.14*(kick or 0)) or 1.18
                yaw=w>0 and (left and -.52 or .09) or 0
                roll=left and -.09-.23*bend or .09+.14*bend
                if w==1 then pitch=pitch+math.asin(clamp((p.dir or ZERO).Y,-.92,.92))*.68 end
            elseif n:find("Elbow") then pitch=w>0 and (left and .36 or .64) or .27
            elseif n:find("Hip") then
                pitch=bike and .99 or 0
                roll=bike and (left and -.31 or .31) or 0
            elseif n:find("Knee") then pitch=bike and -1.26 or 0
            elseif bike then pitch=-.24+tilt*.3 lift=math.sin(tilt)*1.24 end
            if bike or n:find("Shoulder") or n:find("Elbow") then joint.Transform=CFrame.identity end
            local at=CF(rest.Position+UP*lift)*A(pitch,yaw,roll)*rest.Rotation
            if mounted and (n=="RootJoint" or n=="Root") then
                joint.C0=root.CFrame:ToObjectSpace(mounted)*at
            else joint.C0=joint.C0:Lerp(at,1-math.exp(-dt*17)) end
        end
    end
end

local truckScale=1.65
local garageLimit=240
local field={
    -- half-width, half-depth, height, limit
    gun={2.2,2.2,4,10}, auto={2.2,2.2,5.6,10}, crate={1.89,1.3,2.5,1},
    net={2.5/.28,.09,5/.28,50},canopy={2.5/.28,2.5/.28,9,50},
    house={16.5,13.5,20,20},cottage={10.5,9,13,20},
    sack={.5/.28,.5/.28,1/.28,50},block={1.5,.59,3,garageLimit},slab={1.5,1.5,.46,garageLimit},flats={10.5,9,46,4},
    battery={3.2*truckScale,6.4*truckScale,7.6*truckScale,2},scout={1,1,1,2},scope={2,2,7,2},deck={16,16,.32,1},bird={5.5,8,8.6,1},
    barricade={4,1.1,3.8,20},lamp={1,1,8,12},
    tower={3.5,3.5,12,8}
}
local function fieldKey(k,alt)
    return alt and (k=="house" and "cottage" or k=="net" and "canopy") or k
end
local function tag(parent,part,name,text,color,offset,distance)
    local flag=make("BillboardGui",parent,{Name=name,Adornee=part,Size=UDim2.fromOffset(168,34),
        StudsOffsetWorldSpace=UP*offset,MaxDistance=distance,AlwaysOnTop=false})
    local label=make("TextLabel",flag,{Size=UDim2.fromScale(1,1),Text=text,TextColor3=color,
        Font=Enum.Font.GothamBold,TextStrokeTransparency=.12,TextSize=17,BackgroundTransparency=1})
    return flag,label
end
-- Build around the skid datum. All dimensions below (including hit volumes)
-- are in airframe space. Only the completed assembly and world poses scale.
local birdSpec={
    scale=1.4, capacity=7, seat=V(0,2.52,-.96), eye=V(0,3.28,-.94),
    main=V(0,5.86,.16), tail=V(.51,4.03,10.22)
}
local function littleBird(r,box,preview)
    local root=r.root
    local shell,edge,shadow=rgb(56,66,59),rgb(80,90,77),rgb(35,42,38)
    local rubber,alloy,cloth=rgb(20,25,26),rgb(139,151,146),rgb(68,77,65)
    local sin,cos=math.sin,math.cos
    local function oval(n,c,x,y,z,w,h,d,m)
        local p=box(n,c,x,y,z,w,h,d,m)
        make("SpecialMesh",p,{MeshType=Enum.MeshType.Sphere})
        return p
    end
    local function pin(n,c,x,y,z,len,d)
        return box(n,c,x,y,z,len,d,d,metal,nil,Enum.PartType.Cylinder)
    end
    local function line(n,c,a,b,d)
        return tube(root,n,c,CFrame.lookAt((a+b)*.5,b),(a-b).Magnitude+.015,d)
    end
    local function arc(n,c,segments,point,d)
        local a=point(0)
        for i=1,segments do
            local b=point(i/segments)
            line(n,c,a,b,d)
            a=b
        end
    end
    local function stencil(p,face,text,col)
        if preview then return end
        local screen=make("SurfaceGui",p,{Name="Stencil",Face=face,CanvasSize=Vector2.new(420,112),
            LightInfluence=.55,MaxDistance=100})
        return make("TextLabel",screen,{Size=UDim2.fromScale(.96,.92),Position=UDim2.fromScale(.02,.04),
            BackgroundTransparency=1,Text=text,TextColor3=col,TextScaled=true,Font=Enum.Font.GothamBold})
    end
    r.scale=birdSpec.scale
    r.ammo=birdSpec.capacity r.damage=0 r.rounds={} r.indicators={} r.needles={}
    -- Separate the engine volume from the cabin so the pilot has an open sight line.
    r.core=oval("Fuselage",shell,0,2.69,1.74,4.31,4.19,3.54)
    oval("Keel",shadow,0,1.39,-.41,3.94,1.63,5.38)
    oval("Nose",shell,0,1.71,-2.04,3.61,1.19,2.84)
    box("Floor",shadow,0,1.63,-.73,3.55,.18,3.32)
    box("Firewall",shadow,0,2.86,.06,3.56,2.33,.16)
    oval("Crown",shell,0,4.38,-.75,3.52,.84,3.83)
    oval("Gearbox cowl",shadow,0,4.58,.71,2.74,.94,3.36)
    r.glass=oval("Canopy",rgb(97,138,150),0,2.85,-1.34,4.24,3.86,4.54,material.Glass)
    r.glass.Transparency=.58 r.glass.Reflectance=.13
    -- Follow the elliptical canopy with a double sill and an unbroken centre view.
    local function dome(a,e)
        return V(2.15*sin(a)*cos(e),2.85+1.953*sin(e),-1.34-2.31*cos(a)*cos(e))
    end
    arc("Windshield gasket",rubber,16,function(t)return dome((t-.5)*3.6,-.38) end,.115)
    arc("Windscreen rail",edge,16,function(t)return dome((t-.5)*3.6,-.44) end,.081)
    arc("Brow",shadow,12,function(t)return dome((t-.5)*3.36,.98) end,.137)
    for _,q in ipairs(sides) do
        arc("A pillar",shadow,7,function(t)return dome(q*(.91-.17*t),-.41+1.57*t) end,.105)
        arc("Door frame",edge,9,function(t)return dome(q*1.83,-.55+1.91*t) end,.133)
        line("Door post",shadow,V(q*1.77,1.57,.14),V(q*1.69,4.07,.21),.17)
        line("Door sill",shell,V(q*1.77,1.57,.14),dome(q*1.45,-.58),.16)
        line("Grab handle",alloy,dome(q*1.57,-.18),dome(q*1.72,-.18),.058)
        arc("Wiper",rubber,4,function(t)return dome(q*(.09+.51*t),-.37+t*.14) end,.038)
        oval("Sweep pivot",shadow,q*.18,2.14,-3.47,.118,.112,.12)
        arc("Wiper blade",black,3,function(t)return dome(q*(.47+.31*t),-.28+.11*t) end,.043)
        line("Frame brace",shadow,dome(1.83*q,.16),V(1.77*q,3.35,.15),.13)
        box("Hinge",alloy,q*1.835,3.35,.12,.072,.23,.17)
        -- Turbine access, inset slats, service hardware and twin exhausts.
        box("Access panel",shadow,q*2.02,2.87,1.19,.12,1.39,1.63)
        box("Panel skin",shell,q*2.09,2.86,1.2,.044,1.3,1.52)
        box("Intake",rubber,q*2.12,3.17,1.23,.04,.5,1.24)
        for j=-3,3 do
            box("Louvre",edge,q*2.16,3.17,1.23+j*.17,.052,.48,.074,metal,A(.26,0,0))
        end
        local plate=box("Side number",shadow,q*2.13,2.59,1.22,.04,.34,1.2)
        stencil(plate,q>0 and Enum.NormalId.Right or Enum.NormalId.Left,"AX  •  07",rgb(201,200,170))
        for _,z in ipairs({.53,1.87}) do
            for _,y in ipairs({2.32,3.4}) do pin("Fastener",alloy,q*2.127,y,z,.04,.058) end
        end
        pin("Fuel port",shadow,q*1.86,2.99,2.11,.16,.41)
        pin("Fuel cap",edge,q*1.96,2.99,2.11,.077,.3)
        local jet=CF(q*.88,4.05,2.46)*A(-.14,q*.09,0)
        tube(root,"Heat shield",shadow,jet,1.27,.81)
        tube(root,"Turbine duct",steel,jet*CF(0,0,.49),.69,.67)
        tube(root,"Exhaust lip",alloy,jet*CF(0,0,.83),.09,.71)
        tube(root,"Exhaust bore",black,jet*CF(0,0,.88),.035,.59)
        -- Skids with curved toes, two-piece arches, attachment cuffs and textured steps.
        tube(root,"Skid",shadow,CF(q*2.12,.14,.12),6.36,.28)
        arc("Toe",shadow,4,function(t)return V(q*2.12,.14+.55*t*t,-3.04-.83*t) end,.273)
        oval("Toe plug",rubber,q*2.12,.68,-3.87,.28,.28,.28)
        for _,j in ipairs(sides) do
            local z=j*1.79
            local ankle=V(q*2.12,.19,z)
            local elbow=V(q*1.87,.86,z*.95)
            line("Landing strut",edge,ankle,elbow,.179)
            line("Cross tube",shell,elbow,V(q*.78,1.31,z*.86),.196)
            tube(root,"Saddle",rubber,CF(q*2.12,.18,z),.38,.35)
            tube(root,"Clamp",alloy,CF(q*2.12,.18,z),.113,.364)
            line("Step mount",steel,elbow,V(q*2.39,.74,z*.67),.081)
        end
        box("Step",shadow,q*2.39,.77,0,.42,.089,2.79)
        for i=-4,4 do box("Tread",steel,q*2.39,.82,.29*i,.34,.026,.097) end
        box("Pylon",shell,q*2.51,2.37,.16,2.47,.24,1.45)
        box("Pylon trim",edge,q*2.57,2.39,-.58,2.31,.17,.12)
        line("Pylon brace",shadow,V(q*1.71,1.38,1.08),V(q*3.34,2.26,.62),.146)
        box("Position lamp",q<0 and red or mint,q*3.79,2.39,-.45,.16,.12,.19,neon)
    end

    -- One seven-cell rack on the right, optics and landing lamp on the left.
    local rack=V(3.21,1.66,-.32)
    tube(root,"Launcher",shell,CF(rack),3.41,1.29)
    for _,q in ipairs(sides) do
        box("Cradle",shadow,rack.X,2.25,rack.Z+q*.96,.61,.23,.3)
        tube(root,"Band",steel,CF(rack+V(0,0,q*.96)),.126,1.335)
        tube(root,"End ring",edge,CF(rack+V(0,0,q*1.72)),.16,1.33)
    end
    for i=1,birdSpec.capacity do
        local d=i==1 and 0 or .395
        local a=(i-2)*pi/3
        local at=CF(rack+V(d*cos(a),d*sin(a),0))
        tube(root,"Sleeve",alloy,at*CF(0,0,-1.81),.068,.357)
        tube(root,"Empty cell",black,at*CF(0,0,-1.85),.045,.305)
        tube(root,"Vent",rubber,at*CF(0,0,1.81),.037,.32)
        r.rounds[i]=tube(root,"Rocket cap",khaki,at*CF(0,0,-1.9),.088,.244)
    end
    box("Optics mount",shadow,-3.15,2.12,-.36,1.04,.45,1.15)
    for _,q in ipairs(sides) do
        box("Gimbal fork",edge,-3.15+q*.57,1.78,-.51,.115,.85,.53)
        pin("Bearing",steel,-3.15+q*.65,1.58,-.51,.09,.29)
    end
    oval("Sensor turret",shell,-3.15,1.59,-.57,1.12,1.15,1.13)
    for i=1,2 do
        local x,y=-3.67+i*.339,1.66-(i-1)*.14
        local at=CF(x,y,-1.085)
        tube(root,"Lens barrel",black,at,.18,i==1 and .45 or .31)
        tube(root,"Coating",i==1 and sky or bulb,at*CF(0,0,-.099),.024,i==1 and .35 or .226)
        tube(root,"Glint",mint,at*CF(.038,.042,-.118),.025,.053)
    end
    oval("Chin lamp housing",shadow,0,1.42,-3.18,.66,.55,.49)
    tube(root,"Landing light",bulb,CF(0,1.4,-3.38),.048,.35).Material=neon
    -- Recessed cockpit with worn pads, harness, controls and powered instruments.
    if not preview then
        box("Bucket",rubber,0,1.92,-.87,1.83,.4,1.25)
        box("Seat pad",cloth,0,2.12,-.89,1.67,.17,1.13,material.Fabric)
        box("Seat back",rubber,0,2.86,-.27,1.74,1.68,.22,metal,A(.09,0,0))
        box("Headrest",shadow,0,3.69,-.32,.93,.58,.36)
        for _,q in ipairs(sides) do
            box("Harness",khaki,q*.43,2.95,-.43,.144,1.37,.052,material.Fabric,A(.095,0,-q*.1))
            box("Buckle",steel,q*.42,2.81,-.462,.191,.17,.061)
            box("Side bolster",cloth,q*.83,2.4,-.78,.17,.44,.96,material.Fabric)
            box("Pedal",steel,q*.44,1.92,-2.14,.48,.12,.43,metal,A(.38,0,0))
            line("Pedal linkage",alloy,V(q*.44,1.71,-1.89),V(q*.44,1.92,-2.14),.07)
        end
        line("Collective",rubber,V(-.98,1.8,-.52),V(-1.07,2.48,-1.54),.088)
        line("Cyclic",steel,V(0,1.67,-1.78),V(0,2.44,-1.61),.086)
        box("Grip",rubber,0,2.5,-1.61,.14,.27,.15)
        box("Switch",red,.06,2.61,-1.6,.062,.054,.072)
        box("Console",shadow,0,2.21,-2.73,2.41,.84,.49)
        box("Glare shield",rubber,0,2.65,-2.73,2.54,.088,.63)
        local mfd=box("Flight display",black,0,2.466,-2.466,1.07,.256,.047)
        r.display=stencil(mfd,Enum.NormalId.Back,"AX  /  07",mint)
        for i=1,birdSpec.capacity do
            r.indicators[i]=box("Rack lamp",mint,(i-4)*.14,2.288,-2.46,.099,.063,.052,neon)
        end
        for _,q in ipairs(sides) do
            local x=.865*q
            tube(root,"Dial rim",alloy,CF(x,2.38,-2.46),.072,.454)
            tube(root,"Gauge",black,CF(x,2.38,-2.414),.021,.39)
            for i=-3,3 do
                local at=CF(x,2.38,-2.396)*A(0,0,i*.65)*CF(0,.154,0)
                piece(root,"Tick",i==3 and red or ink,at,V(.021,.046,.023),smooth)
            end
            local pivot=V(x,2.38,-2.379)
            local needle=piece(root,"Needle",amber,CF(pivot)*A(0,0,1.95)*CF(0,.06,0),V(.023,.16,.022),neon)
            r.needles[q]={part=needle,pivot=pivot*r.scale}
            for i=1,5 do
                local xx=q*(.52+i*.11)
                box("Toggle",i==5 and amber or steel,xx,2.067,-2.43,.061,.084,.093)
            end
        end
    end

    -- Taper the boom toward the gearbox. Bands, fins and the rotor share its end datum.
    local function boom(t)return V(0,3.23+.8*t,2.37+7.85*t) end
    for i=1,8 do
        local t=(i-1)/8
        local d=1.04-.62*t
        line("Tail boom",i%2==0 and shell or rgb(60,70,62),boom(t),boom(i/8),d)
        line("Joint",shadow,boom(t),boom(t+.01),d+.045)
    end
    line("Tail drive",edge,boom(.03)+UP*.49,boom(.97)+UP*.25,.123)
    for _,q in ipairs(sides) do
        local label=box("Tail code",shell,q*.451,3.53,5.04,.035,.418,1.68,metal,A(-.101,-q*.047,0))
        stencil(label,q>0 and Enum.NormalId.Right or Enum.NormalId.Left,"LB - 07",khaki)
        box("Horizontal stabilizer",shell,q*1.14,3.85,8.64,2.42,.104,1.06,metal,A(0,-q*.11,q*.037))
        box("Endplate",shadow,q*2.35,3.93,8.78,.088,.56,1.06,metal,A(.21,0,0))
        box("Tip marking",khaki,q*2.25,3.95,8.77,.111,.063,1.05)
    end
    for _,t in ipairs({.78,.803}) do
        line("Tail visibility band",khaki,boom(t),boom(t+.012),.616)
    end
    box("Vertical stabilizer",shell,0,4.22,10.06,.186,3.21,1.14,metal,A(.32,0,0))
    box("Rudder",shadow,0,4.22,10.736,.144,3.14,.24,metal,A(.32,0,0))
    box("Tail flash",khaki,0,5.44,10.46,.204,.169,1.17,metal,A(.32,0,0))
    r.beacon=box("Beacon",red,0,5.806,10.58,.15,.126,.22,metal)
    line("Tail guard",steel,V(0,3.79,9.12),V(0,1.63,10.91),.082)
    line("Tail guard brace",steel,V(0,2.73,9.62),V(0,1.63,10.91),.062)
    line("Antenna",rubber,V(0,3.05,3.17),V(0,1.34,4.82),.053)
    pin("Tail gearbox",shadow,.09,4.03,10.22,.63,.49)
    pin("Tail shaft",alloy,.39,4.03,10.22,.35,.17)
    for i,s in ipairs({{4.93,.36,1.07},{5.22,.6,.34},{5.33,.12,.96},{5.49,.145,.71},{5.65,.34,.263}}) do
        tube(root,"Mast",i%2==0 and alloy or shadow,CF(0,s[1],.16)*A(pi/2,0,0),s[2],s[3])
    end
    for i=1,3 do
        local at=CF(0,0,.16)*A(0,2*pi*i/3,0)
        line("Servo",steel,at*V(.68,4.82,0),at*V(.393,5.34,0),.104)
    end
    r.rotor=unit("Rotor",root) r.tail=unit("Tail",root)
    tube(r.rotor,"Rotor head",steel,A(pi/2,0,0),.24,.71)
    tube(r.rotor,"Hub cap",shell,CF(0,.144,0)*A(pi/2,0,0),.139,.53)
    for i=1,5 do
        local at=A(0,2*pi*i/5,0)
        piece(r.rotor,"Grip",edge,at*CF(.638,0,0),V(.82,.14,.22),metal)
        tube(r.rotor,"Pivot",alloy,at*CF(.64,.02,0)*A(pi/2,0,0),.16,.16)
        rod(r.rotor,"Pitch link",alloy,at*V(.36,-.37,.09),at*V(.77,0,.09),.056,.057)
        local blade=at*CF(.965,0,0)*A(.084,0,.019)
        piece(r.rotor,"Spar",shadow,blade*CF(3.27,0,0),V(6.56,.069,.417),metal)
        piece(r.rotor,"Outer blade",rubber,blade*CF(7.5,0,.042),V(1.91,.067,.335),metal)
        piece(r.rotor,"Tip",khaki,blade*CF(8.552,0,.042),V(.209,.069,.335),metal)
    end
    tube(r.tail,"Tail hub",alloy,A(0,pi/2,0),.217,.37)
    for _,q in ipairs(sides) do
        piece(r.tail,"Tail blade",shadow,CF(0,0,q*.7),V(.078,.173,1.36),metal)
        piece(r.tail,"Safety stripe",ink,CF(0,0,q*1.32),V(.08,.174,.107),metal)
        piece(r.tail,"Blade tip",red,CF(0,0,q*1.46),V(.078,.174,.17),metal)
    end
    r.rotor:PivotTo(CF(birdSpec.main))
    r.tail:PivotTo(CF(birdSpec.tail))
    root:ScaleTo(r.scale)
    r.boxes={{V(0,2.65,-.13),V(1.98,1.98,2.77)},{V(0,2.84,-3.24),V(1.46,1.33,.36)},
        {V(0,3.61,6.42),V(.414,.63,3.81)},{V(0,4.13,10.22),V(.23,1.73,.79)},
        {V(3.21,1.68,-.32),V(.65,.75,1.81)},{V(-3.13,1.88,-.24),V(.73,.84,.93)}}
end

local function fieldModel(k,base,preview)
    local root=unit("TCK_"..k,workspace)
    local r={root=root,base=base,scale=1,boxes={}}
    local function box(n,c,x,y,z,w,h,d,m,rot,shape,solid)
        local at=CF(x,y,z)*(rot or CFrame.identity)
        local p=piece(root,n,c,at,V(w,h,d),m or metal,shape)
        if solid then
            p.CanCollide=true p.CanQuery=true
            table.insert(r.boxes,{at.Position,p.Size*.5})
        end
        return p
    end
    local tire=rgb(33,34,32)
    if k=="sack" then
        local w=1/.28
        for i=1,4 do
            local angle=i%2*pi/2
            for _,q in ipairs(sides) do
                local at=angle==0 and V(0,(i-.5)*w/4,q*w*.25) or V(q*w*.25,(i-.5)*w/4,0)
                local a=CF(at)*A(0,angle,0)
                local sand=rgb(145+i*4,131+i*3,98+i*2)
                piece(root,"Hessian",sand,a,V(w-.03,w/4,w*.49),material.Fabric)
                piece(root,"Seam",khaki,a,V(w+.015,.045,w*.505),material.Fabric)
                piece(root,"Tie",olive,a*CF(w*.45,0,0),V(.09,w/4+.018,w*.49),material.Fabric)
            end
        end
        r.collider=box("Stack",olive,0,w/2,0,w-.02,w,w-.02,metal,nil,nil,true)
        r.collider.Transparency=1
    elseif k=="barricade" then
        box("Jersey",steel,0,.52,0,8,1.04,2.2,material.Concrete,nil,nil,true)
        box("Divider",steel,0,2.36,0,8,2.8,.85,material.Concrete,nil,nil,true)
        for i=-3,3 do box("Paint",i%2==0 and red or ink,i,3.14,0,.74,.5,.88,smooth,A(0,0,.34)) end
    elseif k=="lamp" then
        box("Foot",dark,0,.14,0,2,.28,2)
        box("Mast",olive,0,3.8,0,.26,7.6,.26)
        box("Hood",dark,0,7.6,0,2,1.25,1)
        local p=box("Flood",bulb,0,7.53,-.57,1.82,1,.15,neon,A(-.38,0,0))
        make("SpotLight",p,{Range=60,Brightness=4,Angle=80,Face=Enum.NormalId.Front,Shadows=true})
        r.boxes={{V(0,4,0),V(.32,4,.32)},{V(0,7.6,0),V(1,.7,.6)}}
    elseif k=="bridge" or k=="ramp" then
        if k=="ramp" then
            box("Incline",steel,0,2,0,6,4,12,metal,A(0,pi,0),"wedge",true)
            r.boxes={} -- let the engine resolve the slope
        else
            for i=-7,7 do box("Plank",khaki,0,.31,i*1.065,5.2,.38,1.04,material.Wood,nil,nil,true) end
            for _,q in ipairs(sides) do box("Beam",dark,q*2,.13,0,.3,.26,16) end
        end
    elseif k=="tower" then
        for _,q in ipairs(sides) do
            for _,j in ipairs(sides) do
                box("Post",olive,q*3.1,5.93,j*3.1,.38,11.86,.38,metal,nil,nil,true)
            end
            for _,y in ipairs({10.3,11.65}) do
                box("Rail",dark,q*3.1,y,0,.21,.24,6.2,metal,nil,nil,true)
                box("Rail",dark,0,y,-3.1,6.2,.24,.21,metal,nil,nil,true)
            end
            rod(root,"Brace",steel,V(q*3.1,.5,-3),V(q*3.1,9,3),.15,.15)
        end
        box("Platform",khaki,0,9.12,0,7,.4,7,material.Wood,nil,nil,true)
        make("TrussPart",root,{Name="Ladder",Size=V(2,10,2),Anchored=true,Color=olive,CFrame=CF(0,5,4.35)})
    elseif k=="deck" then
        box("Landing",rgb(62,69,67),0,.14,0,32,.28,32,material.Concrete,nil,nil,true)
        for i=1,36 do
            local at=A(0,pi*i/18,0)*CF(0,.29,11.65)
            piece(root,"Circle",ink,at,V(2.07,.04,.41))
            if i%3==0 then piece(root,"Beacon",mint,at*CF(0,.04,2.6),V(.4,.1,.4),neon) end
        end
        for _,q in ipairs(sides) do box("H",ink,q*2.7,.3,0,1.14,.05,10.6) end
        box("H",ink,0,.3,0,5.4,.05,1.15)
        r.supply=box("Flight supplies",olive,13,1.43,13,3.2,2.3,3,metal,nil,nil,true)
        for _,q in ipairs(sides) do box("Strap",khaki,13+q,1.44,13,.32,2.36,3.06) end
        if base then r.sign,r.stock=tag(root,r.supply,"Armory","E   •   70 mm",mint,2.2,48) end
    elseif k=="scope" then
        box("Power unit",olive,0,.65,0,3.6,1.3,3)
        box("Pedestal",dark,0,3.4,0,.46,6,.46)
        r.dish=unit("Dish",root)
        for i=-5,5 do
            piece(r.dish,"Panel",olive,CF(i*.44,0,-.021*i*i)*A(0,i*.09,0),V(.425,2.41,.2),metal)
            for _,q in ipairs(sides) do
                piece(r.dish,"Receiver",steel,CF(i*.44,q*.55,-.15-.021*i*i),V(.31,.82,.1),metal)
            end
        end
        rod(r.dish,"Feed",steel,V(0,-1,0),V(0,0,-1.7),.12,.12)
        piece(r.dish,"Pulse",mint,CF(0,0,-1.7),V(.22,.22,.22),neon)
        r.dish:PivotTo(CF(0,6,0))
        r.boxes={{V(0,3.5,0),V(.7,3.5,.7)},{V(0,6,0),V(2.4,1.2,.5)}}
    elseif k=="scout" then
        local carbon,teal=rgb(31,37,42),rgb(44,118,123)
        r.core=box("Observer",steel,0,.42,0,.78,.31,1.1)
        box("Carbon plate",carbon,0,.57,0,.86,.06,1.14)
        box("Battery",rgb(70,87,91),0,.7,.08,.56,.23,.84)
        box("Transmitter",teal,0,.44,.6,.54,.18,.13)
        for i=-2,2 do box("Heat sink",dark,.085*i,.452,.692,.045,.15,.08) end
        r.gimbal=unit("Gimbal",root)
        piece(r.gimbal,"Housing",carbon,CF(),V(.47,.44,.45),metal,Enum.PartType.Ball)
        for i,c in ipairs({steel,black,teal,sky}) do
            local lens=tube(r.gimbal,"Optic",c,CF(0,0,-.135-i*.055),.067,.4-.057*i)
            lens.Reflectance=i==4 and .55 or .09
        end
        r.gimbal:PivotTo(CF(0,.36,-.67))
        r.props={}
        for _,q in ipairs(sides) do
            box("Belt",black,0,.706,.08+q*.261,.58,.25,.085,material.Fabric)
            box("Skid",carbon,q*.39,.061,0,.065,.09,1.14)
            box("Camera fork",steel,q*.258,.41,-.586,.062,.28,.32)
            rod(root,"Antenna",carbon,V(q*.14,.4,.58),V(q*.35,.96,.91),.046,.046)
            for _,j in ipairs(sides) do
                local x,z=q*1.03,j*.97
                rod(root,"Leg",steel,V(q*.39,.07,j*.33),V(q*.279,.34,j*.33),.054,.054)
                rod(root,"Carbon arm",carbon,V(q*.25,.41,j*.16),V(x,.47,z),.16,.114)
                rod(root,"Motor lead",j>0 and red or teal,V(q*.25,.48,j*.16),V(x,.54,z),.04,.031)
                for i,c in ipairs({black,steel,teal,carbon}) do
                    box("Bell",c,x,.377+.067*i,z,.066,.288,.288,metal,A(0,0,pi/2),Enum.PartType.Cylinder)
                end
                box("LED",j>0 and red or mint,x,.375,z,.14,.08,.14,neon)
                local hub=unit("Scout rotor",root)
                for i=0,2 do
                    local blade=A(0,2*pi*i/3,0)*CF(0,0,-.37)*A(0,.08,.15*j*q)
                    piece(hub,"Blade",carbon,blade,V(.116,.025,.66))
                    piece(hub,"Tip",ink,blade*CF(0,0,-.275),V(.118,.027,.077))
                end
                piece(hub,"Axle",steel,CF()*A(0,0,pi/2),V(.096,.12,.12),metal,Enum.PartType.Cylinder)
                local at=CF(x,.703,z)
                hub:PivotTo(at)
                table.insert(r.props,{hub=hub,at=at,dir=q*j})
            end
        end
        r.boxes={{V(0,.41,0),V(1.24,.46,1.24)}}
    elseif k=="battery" then
        box("Frame",dark,0,1.55,0,4.7,.67,11.4)
        local paint,edge,rubber=rgb(92,105,68),rgb(53,63,45),rgb(24,28,26)
        local cyl=Enum.PartType.Cylinder
        -- Cab floor, firewall and doors leave an actual passenger volume.
        r.scale=truckScale
        r.core=box("Cab",olive,0,1.94,-2.14,4.96,.21,3.52)
        box("Firewall",olive,0,2.88,-3.79,4.96,1.77,.22)
        box("Dashboard",edge,0,3.44,-3.54,4.64,.42,.49)
        box("Rear panel",olive,0,2.87,-.46,4.96,1.81,.18)
        rod(root,"Steering column",dark,V(-1.03,2.36,-3.61),V(-1.03,3.38,-2.99),.11,.11)
        for j=0,11 do
            local at=CF(-1.03,3.38,-2.99)*A(-.69,0,j*pi/6)*CF(0,.415,0)
            piece(root,"Steering wheel",black,at,V(.244,.071,.071),material.Rubber)
        end
        for j=0,2 do
            piece(root,"Spoke",steel,CF(-1.03,3.38,-2.99)*A(-.69,0,j*pi*2/3)*CF(0,.2,0),V(.054,.414,.061),metal)
            tube(root,"Gauge",black,CF(-1.03+.34*(j-1),3.49,-3.28),.061,.246)
        end
        box("Roof",paint,0,4.97,-2.14,5.16,.22,3.75)
        box("Rain channel",edge,0,4.84,-2.14,5.25,.075,3.87)
        box("Rear bulkhead",olive,0,4.25,-.44,4.96,1.34,.15)
        box("Bonnet",olive,0,2.58,-4.65,4.65,1.86,2.24)
        box("Bonnet lip",paint,0,3.54,-4.81,4.73,.11,2.17)
        box("Hood seam",edge,0,3.608,-4.8,.081,.05,2.21)
        box("Grille",black,0,2.54,-5.8,3.08,1.52,.16)
        box("Bumper",edge,0,1.4,-5.97,5.84,.45,.36)
        box("Winch",steel,0,1.48,-6.18,1.56,.36,.26)
        box("Windshield split",edge,0,4.24,-3.935,.12,1.22,.13)
        box("Bed",olive,0,2.14,2.63,5.06,.26,6.04)
        box("Tail bar",dark,0,1.45,5.77,5.49,.42,.31)
        for i=-6,6 do box("Fin",steel,i*.23,2.55,-5.93,.085,1.4,.09) end
        for _,z in ipairs({-4.1,2.18,4.58}) do box("Axle",dark,0,1.17,z,4.77,.28,.28,metal,nil,cyl) end
        r.wheels={}
        for _,q in ipairs(sides) do
            box("Inner door",olive,q*2.412,2.839,-2.16,.135,1.64,3.27)
            box("Seat base",edge,q*1.03,2.25,-2,1.76,.41,1.44)
            box("Cushion",rubber,q*1.03,2.54,-2.09,1.73,.226,1.39)
            box("Backrest",rubber,q*1.03,3.27,-1.47,1.77,1.47,.24,material.Rubber,A(.11,0,0))
            local glass=rgb(79,106,114)
            local shield=box("Windscreen",glass,q*1.21,4.25,-3.93,2.28,1.17,.08,material.Glass)
            shield.Reflectance=.25 shield.Transparency=.48
            rod(root,"Wiper",black,V(q*.35,3.79,-4.01),V(q*1.69,4.21,-4.01),.05,.05)
            box("Glass",glass,q*2.48,4.21,-2.19,.06,1.3,2.86,material.Glass).Transparency=.51
            for _,z in ipairs({-3.77,-.63}) do box("Pillar",paint,q*2.436,4.18,z,.18,1.34,.33) end
            box("Door seam",edge,q*2.49,2.65,-2,.07,1.88,2.46)
            local door=box("Door",paint,q*2.53,2.65,-2,.065,1.78,2.37)
            if not preview then
                local gui=make("SurfaceGui",door,{Name="Fleet number",CanvasSize=Vector2.new(320,240),
                    Face=q>0 and Enum.NormalId.Right or Enum.NormalId.Left,LightInfluence=.76,MaxDistance=135})
                make("TextLabel",gui,{Size=UDim2.fromScale(.66,.38),Position=UDim2.fromScale(.17,.28),
                    Text="016",Font=Enum.Font.GothamBold,TextScaled=true,TextColor3=rgb(209,209,181),
                    TextTransparency=.17,BackgroundTransparency=1})
            end
            for i=1,7 do
                local hue=i%2==0 and rgb(106,98,72) or edge
                box("Weathering",hue,q*2.568,1.83+.037*(i%3),-3.13+.274*i,.024,.044,.16+i*.023,
                    metal,A(.08*math.sin(3*i),0,0))
            end
            box("Handle",steel,q*2.61,3.31,-1.23,.14,.09,.38)
            box("Step",dark,q*2.55,1.45,-1.53,.81,.21,2.76)
            for j=0,5 do box("Step rib",steel,q*2.65,1.57,-.49-j*.41,.59,.046,.09) end
            rod(root,"Mirror stem",edge,V(q*2.4,3.62,-3.7),V(q*3.06,4.39,-3.38),.075,.075)
            box("Mirror case",black,q*3.06,4.37,-3.39,.51,.73,.11)
            box("Mirror",chrome,q*3.06,4.37,-3.32,.42,.64,.04).Reflectance=.48
            box("Arch",paint,q*2.56,2.51,-4.15,1.26,.19,2.87)
            box("Mudguard",edge,q*2.54,2.55,3.37,1.18,.15,4.98)
            box("Mud flap",rubber,q*2.46,1.55,5.83,1.06,1.76,.09)
            tube(root,"Rim",dark,CF(1.93*q,3.11,-5.82),.25,.69)
            tube(root,"Headlight",bulb,CF(1.93*q,3.11,-5.962),.062,.54).Material=neon
            tube(root,"Tail lamp",red,CF(2.07*q,1.48,5.98),.16,.3).Material=neon
            for j=0,4 do
                box("Vent",edge,q*2.343,3.04,-5.42+.26*j,.073,.64,.094)
                tube(root,"Rivet",steel,CF(q*(.39+j*.48),1.41,-6.168),.054,.103)
            end
            box("Tool locker",paint,q*2.04,1.7,.32,1.01,1.02,1.41)
            box("Clasp",chrome,q*2.574,1.82,.33,.06,.24,.14)
            for _,z in ipairs({-4.1,2.18,4.58}) do
                local wheel=unit("Wheel",root)
                piece(wheel,"Tyre",tire,CF(),V(1.1,2.25,2.25),material.Rubber,cyl)
                for j=0,13 do
                    local a=A(j*pi/7,0,0)
                    piece(wheel,"Tread",rubber,a*CF(0,1.128,0),V(1.126,.084,.236),material.Rubber)
                    if j%2==0 then
                        piece(wheel,"Lug",steel,a*CF(q*.676,.374,0),V(.095,.087,.087),metal,cyl)
                    end
                end
                piece(wheel,"Rim",dark,CF(q*.549,0,0),V(.12,1.51,1.51),metal,cyl)
                piece(wheel,"Hub",paint,CF(q*.601,0,0),V(.111,1.19,1.19),metal,cyl)
                piece(wheel,"Cap",edge,CF(q*.69,0,0),V(.199,.52,.52),metal,cyl)
                local at=CF(2.39*q,1.17,z)
                wheel:PivotTo(at)
                table.insert(r.wheels,{hub=wheel,at=CF(at.Position*r.scale),front=z<0})
            end
            rod(root,"Support",steel,V(1.64*q,1.85,4.32),V(1.64*q,4.35,2.54),.27,.28)
            rod(root,"Piston",chrome,V(1.64*q,3.87,2.86),V(1.64*q,4.72,2.17),.16,.16)
        end
        r.rack=unit("Rails",root)
        for _,z in ipairs({-3.1,0,3.1}) do
            piece(r.rack,"Yoke",dark,CF(0,0,z),V(4.84,.18,.21),metal)
        end
        r.rounds={} r.ammo=16
        for i=1,16 do
            local x,y=((i-1)%8-3.5)*.57,i>8 and -.29 or .29
            if i<=8 then piece(r.rack,"Rail",olive,CF(x,0,0),V(.2,.19,9.58),metal) end
            local rocket=tube(r.rack,"Round",khaki,CF(x,y,-.92),6.8,.34)
            tube(rocket,"Collar",dark,CF(x,y,2.56),.21,.37)
            r.rounds[i]=rocket
        end
        r.rack:PivotTo(CF(0,4.76,2.13)*A(.51,0,0))
        root:ScaleTo(r.scale)
        r.boxes={{V(0,1.36,0),V(3.08,1.29,6.06)},{V(0,3.78,-2.18),V(2.58,1.31,1.87)},
            {V(0,3.04,-4.91),V(2.34,.57,1.05)},{V(0,3.38,3.17),V(2.3,1.19,1.64)}}
        r.railShape={base=r.rack.WorldPivot,scale=r.scale,boxes={{ZERO,V(2.43,.49,4.78)}}}
    elseif k=="bird" then
        littleBird(r,box,preview)
    end
    root:PivotTo(base)
    return r
end

local function battleMode(api,user,input,tr,scene,remote,slots,audio,avatar,ground,filters,current,leave,saveSettings)
    local uid=tostring(user.UserId)
    local function id() return math.random(1,1000000000) end
    local b={items={},order={},w=0,ammo=30,next=0,kick=0,fire=false,hits={},impacts={},seq=0,life=id(),untilTime=0,fx={},spin=0}
    local function drop(t,k)
        if t[k] then dispose(t[k]) t[k]=nil end
    end
    local function rootOf(player)
        local char=player and player.Character
        return char and char:FindFirstChild("HumanoidRootPart")
    end
    local function round(n) return math.floor(n*100+.5)*.01 end
    local function pos(x) return V(x[1],x[2],x[3]) end
    local function vector(v) return {round(v.X),round(v.Y),round(v.Z)} end
    local point=encodeFrame
    local function away(r)
        return not r or not r.Parent or not workspace.CurrentCamera
    end
    local function info(ru,en)
        api:Notify(tr(ru,en),"info")
    end
    -- IDs are scoped to one owner. Only the local order is editable.
    local function create(kind,at,i,alt,player,legacy,previous)
        local r
        if kind=="bike" then r=pitbike() bikePose(r,at)
        elseif kind=="gun" or kind=="auto" then r=turret(at,kind=="auto")
        elseif kind=="crate" then
            local root=unit("TCK_Supply",workspace)
            piece(root,"Case",olive,at*CF(0,1.16,0),V(3.64,2.28,2.42),material.Wood)
            local lid=piece(root,"Lid",khaki,at*CF(0,2.35,0),V(3.78,.22,2.56),material.Wood)
            for _,q in ipairs(sides) do
                piece(root,"Belt",dark,at*CF(1.34*q,1.24,0),V(.21,2.49,2.59),metal)
                for j=-1,1 do
                    piece(root,"Stencil",ink,at*CF(j*.36,1.22,1.23*q),V(.21,.76,.045))
                end
            end
            r={root=root,base=at,scale=1,boxes={{V(0,1.24,0),V(1.88,1.24,1.3)}}}
            if i~=0 then r.sign=tag(root,lid,"Owner",tostring((player or user).Name),ink,1.3,65) end
        elseif kind=="house" or kind=="flats" or kind=="net" or kind=="wall" or kind=="block" or kind=="slab" then
            r=structure(kind,at,i,alt,legacy,previous)
        else r=fieldModel(kind,at,i==0) end
        -- These builders author parts in world coordinates. Give the
        -- assembled model its real pivot before gravity or interpolation.
        if r.parts or kind=="crate" or kind=="auto" or kind=="gun" then r.root.WorldPivot=at end
        r.id,r.slot=i,kind
        return r
    end
    local function leaf(r,dt)
        if r.hatch and not r.lost[r.hatch] and r.lidPose~=r.lid then
            local sz=r.hatchSize
            local at=r.hatchAt*CF(-sz.X/2,0,0)*A(0,0,r.lid and pi/2 or 0)*CF(sz.X/2,0,0)
            r.parts[r.hatch].CFrame=at
            r.boxes[r.hatch]={r.base:PointToObjectSpace(at.Position),r.lid and V(sz.Y,sz.X,sz.Z)*.5 or sz*.5}
            r.lidPose=r.lid
        end
        if not r.door then return end
        if r.lost[r.door] then r.handle.Transparency=1 return end
        local goal=r.open and 1 or 0
        if r.fraction==goal then return end
        local t=dt and (r.fraction or 0) or goal
        t=t+clamp(goal-t,-(dt or 0)*3.3,(dt or 0)*3.3)
        r.fraction=t
        local at=r.hinge*A(0,pi*.5*t,0)*CF(1.5,0,0)
        r.parts[r.door].CFrame=at
        r.handle.CFrame=at*CF(1.14,-.09,0)
        local box=r.boxes[r.door]
        box[1]=r.base:PointToObjectSpace(at.Position)
        box[2]=t>.5 and V(.12,2.99,1.49) or V(1.49,2.99,.12)
    end
    function b:toggle(r)
        scene.dirty=true
        r.open=not r.open
        audio:one("door",.7,r.open and 1.15 or .92)
    end
    b.angles={} b.rockets=5 b.tools={}
    local function live(r) return not r.broken and not r.torn end
    local function total(k)
        local n,first=0
        for _,r in ipairs(b.order) do
            if (k=="house" and r.slot=="house" or fieldKey(r.slot,r.alt)==k) and live(r) then
                n=n+1 first=first or r
            end
        end
        return n,first
    end
    local function countLabel(kind)
        local entry=b.counters and b.counters[kind]
        if not entry then return end
        local n=total(kind=="cottage" and "house" or kind)
        if kind=="house" or kind=="cottage" then n=n+total("flats") end
        local cap=field[kind] and field[kind][4] or 10
        entry.button.Text=entry.title.."   "..n.."/"..cap
        entry.button.TextColor3=n>=cap and amber or ink
    end
    function b:counts(r)
        countLabel(fieldKey(r.slot,r.alt))
        if r.slot=="house" or r.slot=="flats" then countLabel("house") countLabel("cottage") end
    end
    function b:erase(r)
        if not r or self.items[r.id]~=r then return end
        if r.slot=="bird" and not r.broken then self.storedRockets=r.ammo end
        if r==self.control then self:exitField(true) end
        if r==self.link then self.link=nil end
        if r==self.service then self.service=nil end
        if r==self.rideItem then self:dismount() end
        if r==self.stationItem then self:off() end
        scene.dirty=true
        self.items[r.id]=nil
        for i,v in ipairs(self.order) do
            if v==r then table.remove(self.order,i) break end
        end
        dispose(r)
        self:counts(r)
    end
    function b:cancelBuild()
        if self.preview then dispose(self.preview) self.preview=nil end
        self.build=nil
        if self.buildUI then self.buildUI.Visible=false end
    end
    function b:clearItems()
        self:cancelBuild()
        for i=#self.order,1,-1 do self:erase(self.order[i]) end
    end
    local function spawnItem(k,at,alt)
        local key=fieldKey(k,alt)
        local cap=field[key] and field[key][4] or 10
        for j=#b.order,1,-1 do
            local old=b.order[j]
            if not live(old) and (old.slot==k or #b.order>=garageLimit) then b:erase(old) end
        end
        local n,first=total(k=="house" and k or key)
        if (k=="house" or k=="flats") and total("house")+total("flats")>=field.house[4] then
            info("Лимит домов  ·  20","House limit  ·  20") return
        end
        if n>=cap then
            if k=="block" or k=="slab" or k=="flats" or k=="net" or k=="crate" or k=="scout" or k=="bird" or k=="deck" or k=="sack" then
                info("Лимит объектов  ·  "..cap,"Object limit  ·  "..cap) return
            end
            b:erase(first)
        end
        if #b.order>=garageLimit then info("Гараж заполнен","Garage full") return end
        local i=id()
        while b.items[i] do i=id() end
        local r=create(k,at,i,alt)
        if k=="bird" then r.ammo=math.min(b.storedRockets or birdSpec.capacity,birdSpec.capacity) b.storedRockets=nil end

        b.items[i]=r
        scene.dirty=true
        b.order[#b.order+1]=r
        b:counts(r)
        audio:one("latch",.8,.93)
        return r
    end
    local function crateAlert(player)
        if not b.notice or not player then return end
        local name=tostring(player.Name or player.UserId)
        b.notice.Text=tr("Ящик игрока "..name.." уничтожен",name.."’s supply crate was destroyed")
        b.notice.Visible=true
        b.noticeUntil=scene.now+4
    end
    local function ruin(r,player)
        if r.broken then return end
        scene.dirty=true
        r.broken=true
        if r.slot=="scout" then audio:scout(r,0,false) end
        if r.sign then r.sign:Destroy() r.sign=nil end
        if r.slot=="lamp" then
            local lamp=r.root:FindFirstChild("Flood")
            if lamp then lamp:FindFirstChildOfClass("SpotLight").Enabled=false end
        end
        if b.items[r.id]==r then
            if r==b.link then b.link=nil end
            if r==b.control then b:exitField(true) end
            if r.slot=="bird" then b.cool=scene.now+120 b.storedRockets=nil end
            b:counts(r)
        end
        if r.slot=="crate" then crateAlert(player) end
        if r==b.rideItem then b:dismount() end
        if r==b.stationItem then b:off() end
        if r.slot=="bird" or r.slot=="scout" then
            local groundHit=ground(r.base.Position+UP*.2,3000)
            if groundHit then
                r.base=CF(groundHit.Position)*r.base.Rotation
                r.root:PivotTo(r.base)
            end
        end
        r.root.Name="TCK_Scrap"
        for _,part in ipairs(r.root:GetDescendants()) do
            if part:IsA("SurfaceGui") then part.Enabled=false
            elseif part:IsA("BasePart") then
                local p=r.base:PointToObjectSpace(part.Position)
                part.CanCollide=false part.CanQuery=false
                part.Color=dark
                part.Material=metal
                part.CFrame=r.base*CF(p.X+p.Y*.33,.12+p.Y*.18,p.Z)*A(p.Z,.32,p.X)*r.base:ToObjectSpace(part.CFrame).Rotation
            end
        end
        r.boxes={{V(.5,.52,0),V(1.6,.65,2.5)}}
    end
    function b:blastAt(p)
        for _,r in ipairs(self.order) do
            if not r.parts and not r.broken and r.slot~="deck" and r.slot~="bird" and
                (r.base.Position+UP*(1.7*r.scale)-p).Magnitude<=(r.slot=="sack" and 2.6 or 8*r.scale) then ruin(r,user) end
        end
    end
    local function restore()
        local cam=b.camera
        if cam and cam.Parent then cam.FieldOfView=b.fov end
        if b.camHum and b.camHum.Parent and b.camHum.CameraOffset==b.offset then b.camHum.CameraOffset=b.oldOffset end
        b.camHum,b.oldOffset,b.offset=nil,nil,nil
        if b.oldMode then user.CameraMode=b.oldMode end
        if b.oldMouse then input.MouseBehavior=b.oldMouse input.MouseIconEnabled=b.oldIcon end
        b.oldMode,b.oldMouse,b.camera,b.zoom,b.first=nil,nil,nil,false,false
    end
    function b:off()
        restore()
        if self.viewport then self.viewport.Visible=false end
        drop(self,"held")
        self.punch,self.drift,self.close,self.aimMode=0,0,false,nil
        self.w,self.fire,self.reload,self.ads,self.kick,self.aimKey=0,false,nil,0,0,nil
        for _,tool in pairs(self.tools) do
            if user.Character and tool.Parent==user.Character then tool.Parent=user:FindFirstChildOfClass("Backpack") end
        end
        if self.station then
            local g=self.stationItem
            g.head:PivotTo(g.base*CF(0,3,0))
            g.seat:PivotTo(g.base)
            self:releaseSeat(self.station)
            self.station,self.stationItem=nil,nil
        end
    end
    function b:releaseSeat(m)
        local hum,root=m.hum,m.root
        if hum.Parent then
            hum.Sit=false
            hum.AutoRotate=m.auto
            if hum.WalkSpeed==0 then hum.WalkSpeed=m.speed end
            hum:Move(ZERO,false)
        end
        if root.Parent then
            root.Anchored=m.anchor
            root.AssemblyLinearVelocity=ZERO
            root.AssemblyAngularVelocity=ZERO
            local at=m.flat
            for _,side in ipairs(sides) do
                local exit=at*V(side*(m.clearance or 3.4),4,0)
                local floor=ground(exit,8)
                if floor and floor.Normal.Y>.7 and not workspace:Raycast(root.Position,exit-root.Position,b.ray) then
                    root.CFrame=CF(floor.Position+UP*m.foot)*at.Rotation
                    break
                end
            end
        end
        stance(self,nil)
    end
    function b:dismount()
        local m=self.ride
        if not m then return end
        bikePose(self.rideItem,m.flat,0)
        self:releaseSeat(m)
        self.ride,self.rideItem,self.stunt=nil,nil,false
        audio:parkBike()
    end
    local function sit(r,char,hum,root)
        filters(char)
        local look=r.base.LookVector
        local m={hum=hum,root=root,anchor=root.Anchored,auto=hum.AutoRotate,speed=hum.WalkSpeed,
            foot=height(hum,root,char),yaw=math.atan2(-look.X,-look.Z),tilt=0,roll=0,
            frame=r.base,flat=r.base,velocity=0,turn=0}
        hum.WalkSpeed,hum.AutoRotate,hum.Sit=0,false,true
        hum:Move(ZERO,false)
        root.Anchored=true
        root.AssemblyLinearVelocity=ZERO
        root.AssemblyAngularVelocity=ZERO
        return m
    end
    local hide,show=visibility()
    function b:reset(full)
        self:exitField(true)
        self:clearSignals()
        stance(self,nil)
        self:cancelBuild()
        self:off()
        self:dismount()
        self.dead=nil
        drop(self,"fallen")
        show()
        self.life=id()
        self.impacts={}
        self.stunt=false
        scene.slide=false
        if full then
            self:clearItems()
            for _,e in ipairs(self.fx) do if e.part then e.part:Destroy() end end
            self.fx={}
            self.hits={}
        end
    end
    local function down()
        if b.dead then return end
        b:exitField(true)
        b:cancelBuild()
        b:off()
        b:dismount()
        leave()
        scene:closeChute()
        b.dead=scene.now+5
        b.hitAt=scene.now
        audio:one("impact",1,.71)
    end
    function b:equip(kind)
        if self.w==kind then self:off() return end
        if self.dead or self.control or current() or remote.flight or remote.open or scene.chute then return end
        self:cancelBuild()
        self:off()
        local char,hum,root=avatar()
        if self.ride then char,hum,root=user.Character,self.ride.hum,self.ride.root end
        local cam=workspace.CurrentCamera
        if not root or not cam then return end
        if kind==3 then
            local r=self.stationItem
            if not r or r.broken or self.ride or (root.Position-r.base.Position).Magnitude>9 then return end
            self.station=sit(r,char,hum,root)
            r.ammo=r.ammo or 60
        else
            self.held=weapon(kind)
            pcall(function()
                local bag=user:FindFirstChildOfClass("Backpack")
                if not bag then return end
                local tool=self.tools[kind]
                if not tool or not tool.Parent then
                    local name=kind==1 and "АК" or "РПГ"
                    tool=make("Tool",bag,{Name=name,ToolTip="AXAHUB • "..name,RequiresHandle=false,CanBeDropped=false})
                    self.tools[kind]=tool
                    api:Connect(tool.Unequipped,function()
                        if self.tools[kind]==tool and self.w==kind and tool.Parent~=user.Character then self:off() end
                    end)
                    api:Connect(tool.Equipped,function()
                        if self.tools[kind]==tool and self.w~=kind then self:equip(kind) end
                    end)
                end
                self.w=kind
                tool.Parent=char
            end)
        end
        self.camera,self.fov,self.oldMode=cam,cam.FieldOfView,user.CameraMode
        if hum.CameraOffset then
            self.camHum,self.oldOffset,self.offset=hum,hum.CameraOffset,hum.CameraOffset
            if self.station then self.offset=ZERO hum.CameraOffset=ZERO end
        end
        self.oldMouse,self.oldIcon=input.MouseBehavior,input.MouseIconEnabled
        self.first=user.CameraMode==Enum.CameraMode.LockFirstPerson
        self.w,self.drawAt,self.swayX,self.swayY=kind,scene.now,0,0
        if kind==2 and self.rockets>0 and (self.ready or 0)>scene.now then self.reload=self.ready-4.5 self.duration=4.5 end
        audio:one("latch",.8,1.1)
    end
    function b:place(k)
        if self.dead or self.control or current() or remote.flight or remote.open or self.ride or self.station or scene.chute then return end
        local char,hum,root=avatar()
        if not root or hum.FloorMaterial==material.Air then
            info("Сначала встань на землю.","Stand on the ground first.") return
        end
        self:off()
        self:cancelBuild()
        filters(char)
        local look=root.CFrame.LookVector
        local angle=math.atan2(-look.X,-look.Z)
        local alt=k=="canopy" or k=="cottage"
        if alt then k=k=="canopy" and "net" or "house" end
        if k~="bike" then
            local key=fieldKey(k,alt)
            self.build={angle=self.angles[key] or math.floor(angle*12/pi+.5)*pi/12,k=k,alt=alt,key=key}
            self.preview=create(k,CF(),0,alt)
            self.preview.tint={}
            if self.preview.sign then self.preview.sign.Enabled=false end
            for _,p in ipairs(self.preview.root:GetDescendants()) do
                if p:IsA("BasePart") then
                    table.insert(self.preview.tint,p)
                    p.CanCollide=false p.CanQuery=false p.CastShadow=false
                    p.Transparency=k=="house" and .68 or .37
                    p.Material=neon
                end
            end
            if self.buildUI then self.buildUI.Visible=true end
            if api.SetMenuVisibleInstant then api:SetMenuVisibleInstant(false) end
            return
        end
        local yaw=A(0,angle,0)
        local dist=k=="bike" and 4.5 or 5.7
        -- Prefer an unoccupied position within reach of E, also for repeat spawns.
        local width=k=="bike" and 1.12 or 1.94
        local function clear(at)
            local function available(p)
                for _,obj in pairs(p.items or {}) do
                    if not obj.parts and (obj.base.Position-at).Magnitude<width+(obj.slot=="bike" and 1.12 or 1.94) then
                        return false
                    end
                end
                return true
            end
            if not available(self) then return false end
            for _,p in pairs(scene.peers) do if not available(p) then return false end end
            return true
        end
        for _,x in ipairs({0,-4,4}) do
            local pos=root.Position+yaw.LookVector*dist+yaw.RightVector*x
            local hit=ground(pos+UP*2,22)
            if hit and hit.Normal.Y>=.85 and clear(hit.Position) and
                not workspace:Raycast(root.Position,pos-root.Position,self.road) then
                spawnItem(k,CF(hit.Position)*yaw)
                return
            end
        end
        info("Нужно свободное место на ровной земле.","Find a clear, level area.")
    end
    local function ride(dt,m)
        local root=m.root
        if away(root) or not m.hum.Parent or m.hum.Health<=0 then b:dismount() return end
        local function key(k) return input:IsKeyDown(k) and 1 or 0 end
        local K=Enum.KeyCode
        local gas,turn=key(K.W)-key(K.S),key(K.A)-key(K.D)
        if input.TouchEnabled and not input.KeyboardEnabled and m.hum.MoveDirection.Magnitude>.15 then
            local dir=m.hum.MoveDirection
            local diff=math.atan2(-dir.X,-dir.Z)-m.yaw
            turn=clamp(math.atan2(math.sin(diff),math.cos(diff))*2,-1,1)
            gas=dir.Magnitude
        end
        if input:GetFocusedTextBox() or remote.inMenu or remote.unfocused or (remote.menu and remote.menu.Visible) then gas,turn=0,0 end
        m.hum.Sit=true
        m.hum.Jump=false
        local remaining=dt
        while remaining>.00001 do
            local step=math.min(remaining,1/60)
            remaining=remaining-step
            local speed=m.velocity
            local goal=gas*(gas<0 and 13 or 61)
            local rate=gas==0 and 15 or gas*speed<0 and 62 or 32
            speed=speed+clamp(goal-speed,-rate*step,rate*step)
            m.turn=damp(m.turn,turn*.56/(1+(speed/26)^2),10,step)
            local ds=speed*step
            local angle=m.yaw+ds*math.tan(m.turn)/3.32
            local forward=A(0,angle,0).LookVector
            local p=m.flat.Position+forward*ds
            local floor=ground(p+UP*2.15,4.35)
            local block
            if abs(ds)>.00001 then
                local sign=ds>0 and 1 or -1
                block=workspace:Blockcast(m.flat*CF(0,1.93,-sign*1.95),V(1.43,2.52,.38),
                    forward*(ds+sign*.45),b.road)
            end
            if floor and floor.Normal.Y>.67 and abs(floor.Position.Y-m.flat.Position.Y)<1.12
                and not (block and abs(block.Normal.Y)<.65) then
                m.yaw,m.velocity=angle,speed
                local along=forward-floor.Normal*forward:Dot(floor.Normal)
                m.flat=CFrame.lookAt(floor.Position,floor.Position+along,floor.Normal)
            else m.velocity=0 end
        end
        local wheelie=(b.stunt or key(K.LeftControl)+key(K.RightControl)+key(K.LeftShift)>0)
            and gas>=0 and m.velocity>7 and not input:GetFocusedTextBox() and not remote.inMenu and not remote.unfocused
        m.balance=wheelie and (m.balance or 0)+dt or math.max(0,(m.balance or 0)-dt*2)
        if m.balance>2.65 then
            b:dismount()
            m.hum.Jump=true
            root.AssemblyLinearVelocity=m.flat.LookVector*8+UP*6
            audio:one("impact",.6,.9)
            info("Потеря равновесия! Отпускай Ctrl раньше.","Lost balance! Release Ctrl earlier.")
            return
        end
        m.tilt=damp(m.tilt,wheelie and .76 or 0,6,dt)
        m.roll=damp(m.roll,turn*clamp(abs(m.velocity)/36,0,1)*.39,8,dt)
        m.frame=m.flat*CF(0,.86,1.66)*A(m.tilt,0,m.roll)*CF(0,-.86,-1.66)
        root.CFrame=m.frame*CF(0,3.39,.58)
        bikePose(b.rideItem,m.frame,m.turn,true)
        audio:motor(m.velocity,gas,dt)
    end
    local function animate(e)
        e.age=0
        b.fx[#b.fx+1]=e
    end
    function b:shatter(part)
        audio:one("impact",.52,1.72)
        for i=1,9 do
            local chip=piece(part,"Shard",sky,part.CFrame*CF(math.sin(i)*.45,0,math.cos(i)*.45),
                V(.11,.18,.06),material.Glass,"wedge")
            animate({part=chip,shard=V(math.sin(i)*3,i%4,math.cos(i)*3),life=.42})
        end
    end
    local rubble={}
    function b:settle(p,point)
        local s=p.Size
        local w,h,d,tilt=s.X,s.Y,s.Z,CFrame.identity
        if s.X<math.min(s.Y,s.Z) then w,h,tilt=s.Y,s.X,A(0,0,pi/2)
        elseif s.Z<s.Y then h,d,tilt=s.Z,s.Y,A(pi/2,0,0) end
        local y=point.Y
        local tile={x=point.X,z=point.Z,w=w,d=d,floor=point.Y}
        -- At late join, a large damaged house can have hundreds of fragments.
        -- Compare only fragments sharing a horizontal cell.
        for x=math.floor((point.X-w*.5)/8),math.floor((point.X+w*.5)/8) do
            for z=math.floor((point.Z-d*.5)/8),math.floor((point.Z+d*.5)/8) do
                local key=x..":"..z
                local cell=rubble[key]
                if not cell then
                    cell=setmetatable and setmetatable({},{__mode="k"}) or {}
                    rubble[key]=cell
                end
                for other,q in pairs(cell) do
                    if not other.Parent or other.Transparency>=1 then cell[other]=nil
                    elseif abs(q.x-point.X)<(w+q.w)*.5 and abs(q.z-point.Z)<(d+q.d)*.5 and q.floor<=point.Y+1 then
                        y=math.max(y,q.top)
                    end
                end
                cell[p]=tile tile.top=y+h+.012
            end
        end
        if y>point.Y+1.6 then p.Transparency=1 return end
        p.CFrame=CF(point.X,y+h*.5+.012,point.Z)*tilt
        tile.top=y+h+.012
    end
    function b:fall(part,v,i,torn)
        animate({part=part,fall=true,v=v,spin=V(i%5-2,i%3,2.4+i%4),torn=torn,life=2.4})
    end
    local function plume(at,velocity,radius,life,color)
        if #b.fx>=155 then return end
        local p=piece(scene:pile(),"Smoke wisp",color,CF(at),V(.08,.08,.08),smooth,Enum.PartType.Ball)
        p.Transparency=.73
        animate({part=p,cloud=true,v=velocity,radius=radius,life=life})
    end
    local function strike(e)
        if #b.fx>147 or e.surface=="user" then return end
        local n=e.normal or -e.dir
        local start=e.to+n*.04
        local hard=e.hard or e.surface=="v" or e.surface=="p" or e.surface=="battery" or e.surface=="gun"
        local fabric=e.surface=="net" or e.surface=="sack"
        local color=hard and rgb(152,156,158) or fabric and khaki or rgb(168,155,134)
        plume(start,n*1.6+UP*.8,fabric and .46 or .91,.33,color)
        for j=1,hard and 5 or fabric and 2 or 4 do
            local r=V(math.random()-.5,math.random()-.5,math.random()-.5)
            local velocity=(r-n*r:Dot(n))*(hard and 15 or 8)+n*(1.3+math.random()*4)+UP*2
            local spark=hard and j%2==1
            local dust=piece(scene:pile(),spark and "Spark" or "Impact fleck",spark and amber or color,
                CFrame.lookAt(start,start+velocity),spark and V(.025,.025,.21) or V(.055,.042,.074),spark and neon or smooth)
            animate({part=dust,shard=velocity,life=.12+math.random()*.14})
        end
    end
    local function effects(dt)
        if scene.now>=(b.pruneAt or 0) then
            b.pruneAt=scene.now+6
            for key,cell in pairs(rubble) do
                for piece in pairs(cell) do if not piece.Parent then cell[piece]=nil end end
                if not next(cell) then rubble[key]=nil end
            end
        end
        for i=#b.fx,1,-1 do
            local e=b.fx[i]
            local p=e.part
            e.age=e.age+dt
            local t=math.min(1,e.age/e.life)
            local expired=not p.Parent or t>=1
            if p.Parent and e.fall then
                local delta=e.v*dt
                e.v=e.v-UP*(50*dt)
                local floor=workspace:Raycast(p.Position,delta-UP*.2,b.ray)
                if (floor and floor.Normal.Y>.65 and delta.Y<0) or expired then
                    if expired then floor=workspace:Raycast(p.Position,-UP*1000,b.ray) end
                    if e.torn and floor then
                        local size=p.Size
                        local tilt=size.Y>size.X and size.Y>size.Z and A(0,0,pi/2) or CFrame.identity
                        p.CFrame=CF(floor.Position+UP*.07)*A(0,e.spin.Z*e.age,0)*tilt
                    elseif floor and floor.Normal.Y>.65 then b:settle(p,floor.Position)
                    else p.Transparency=1 end
                    expired=true
                else
                    local w=e.spin*dt
                    p.CFrame=(p.CFrame+delta)*A(w.X,w.Y,w.Z)
                end
            elseif p.Parent and e.flight then
                local point=e.a:Lerp(e.to,t)
                p.CFrame=CF(point)*e.rot
                p.Transparency=t^5
                e.halo.CFrame=p.CFrame*CF(0,0,.082)
                e.halo.Transparency=.59+.41*t^3
                if expired and e.strike then strike(e) end
            elseif p.Parent and e.cloud then
                local diameter=.08+e.radius*(1-(1-t)^2)
                p.Size=V(diameter,diameter*.84,diameter)
                p.CFrame=p.CFrame+(e.v*(1-t)+UP*.74)*dt
                p.Transparency=.73+.27*t
            elseif p.Parent and e.case then
                local delta=e.v*dt-UP*(31*dt*dt)
                e.v=e.v-UP*(62*dt)
                local floor=not e.bounced and delta.Y<0 and workspace:Raycast(p.Position,delta,b.ray)
                if floor then
                    e.v=(e.v-floor.Normal*(1.42*e.v:Dot(floor.Normal)))*.68
                    e.bounced=true
                    p.CFrame=CF(floor.Position+floor.Normal*.04)*p.CFrame.Rotation
                else p.CFrame=(p.CFrame+delta)*A(9*dt,18*dt,-14*dt) end
                p.Transparency=t^6
            elseif p.Parent and e.shard then
                p.CFrame=(p.CFrame+(e.shard-UP*e.age*24)*dt)*A(dt*8,0,dt*4)
                p.Transparency=t
            elseif p.Parent and e.rocket then
                local at=e.a:Lerp(e.to,t)
                if e.arc then
                    at=at+UP*(4*e.arc*t*(1-t))
                    p.CFrame=CFrame.lookAt(at,at+(e.to-e.a)+UP*(4*e.arc*(1-2*t)))
                else p.CFrame=CF(at)*e.rot end
                if e.jet then
                    e.jet.CFrame=p.CFrame*CF(0,0,.96)
                    e.jet.Transparency=.12+.33*math.sin(48*e.age)^2
                    if e.age>=e.next and t<.93 then
                        e.next=e.age+.048
                        plume(e.jet.Position,-p.CFrame.LookVector*2.7,.86,.4,rgb(176,178,171))
                    end
                end
            elseif p.Parent then
                if e.source and e.source.muzzle and e.source.root.Parent then
                    p.CFrame=CF(e.source.muzzle)*e.source.body.WorldPivot.Rotation*e.offset
                end
                if e.lamp then e.lamp.Brightness=(1-t)^2*3.6 end
                p.Transparency=t*t
            end
            if expired then
                if not e.fall then p:Destroy() end
                table.remove(b.fx,i)
                if e.done then e.done() end
            end
        end
    end
    local function trace(a,z,k,done,arc,source,hit)
        local len=(z-a).Magnitude
        if len<.01 then if done then done() end return end
        if k==2 then
            local rot=CFrame.lookAt(a,z).Rotation
            local p=piece(scene:pile(),"Rocket",olive,CF(a)*rot,V(.224,.224,1.61),metal)
            local jet=piece(p,"Exhaust",rgb(255,172,78),p.CFrame*CF(0,0,.96),V(.152,.152,.59),neon,Enum.PartType.Ball)
            make("PointLight",jet,{Brightness=1.8,Range=4,Color=amber})
            plume(a,-rot.LookVector*4,1.34,.42,rgb(187,181,164))
            animate({part=p,rocket=true,jet=jet,next=0,a=a,to=z,rot=rot,arc=arc,life=clamp(len/195,.09,3.8),done=done})
        else
            local dir=(z-a).Unit
            local at=CFrame.lookAt(a,a+dir)
            if #b.fx<150 then
                local port=source and source.body.WorldPivot*CF(.164,.069,-.11) or at*CF(.12,.03,1.51)
                local shell=piece(scene:pile(),"Case",brass,port,V(.118,.05,.05),metal,Enum.PartType.Cylinder)
                animate({part=shell,case=true,v=port.RightVector*(4.9+math.random()*2)+
                    UP*(2.6+math.random()*1.7)-port.LookVector*(1+math.random()*2),life=.78})
            end
            -- A moving core with a translucent jacket, followed by a small
            -- impact puff. Hits still resolve on the original shot clock.
            if #b.fx<160 then
                local width=k==3 and .126 or .079
                local core=piece(scene:pile(),"Bullet",bulb,at,V(width,width,.29),neon,Enum.PartType.Ball)
                local halo=piece(core,"Glow",rgb(255,134,83),at,V(width*1.94,width*1.94,.48),neon,Enum.PartType.Ball)
                halo.Transparency=.66
                animate({part=core,halo=halo,flight=true,a=a,to=z,rot=at.Rotation,dir=dir,
                    life=clamp(len/1400,.055,.32),strike=hit or (not source and len<875),
                    normal=hit and hit.Normal,surface=hit and (hit.slot or hit.s),hard=hit and hit.metal})
            end
            if done then done() end
        end
        local at=CFrame.lookAt(a,z)
        if #b.fx<155 then
            local size=(k==3 and 1.4 or k==2 and 1.7 or 1)*(.78+math.random()*.38)
            plume(a,at.LookVector*2.7+UP*.52,.48*size,.29,rgb(180,185,184))
            local roll=math.random()*pi
            for i=0,2 do
                local offset=A(0,0,roll+i*pi*.5)*CF(0,0,-.19*size)
                local core=i==0
                local flash=piece(scene:pile(),core and "Muzzle" or "Flash petal",core and ink or rgb(255,152,63),
                    at*offset,(core and V(.115,.115,.41) or V(.35,.03,.24))*size,neon,Enum.PartType.Ball)
                local lamp=core and make("PointLight",flash,{Brightness=3.6,Range=6*size,Color=amber})
                animate({part=flash,life=core and .043 or .027,source=source,offset=offset,lamp=lamp})
            end
        end
        audio:report(k==2 and "launch" or k==3 and "cannon" or "rifle",a)
    end
    b.road=scene.road
    b.ray=RaycastParams.new()
    b.ray.FilterType=Enum.RaycastFilterType.Exclude
    local function rayObjects(from,to,hit,drone,extra,selecting)
        local d=to-from
        if d.Magnitude<.001 then return hit end
        local limit=hit and math.min(1.00001,(hit.Position-from).Magnitude/d.Magnitude) or 1.00001
        local dir=d.Unit
        local a=CFrame.lookAt(from,to)
        local function test(r,slot,owner)
            if not r or (r.torn and not selecting) or (not selecting and not drone and (r==b.rideItem or r==b.stationItem or r==b.control)) then return end
            local offset=r.base.Position-from
            local near=from+dir*clamp(offset:Dot(dir),0,d.Magnitude)
            if (near-r.base.Position).Magnitude>(slot=="flats" and 52 or 34)+extra then return end
            local shape=r
            if (selecting or (drone and not r.mesh)) and slot=="net" then
                local half=2.5/.28
                if not r.alt then shape={base=r.base,scale=1,boxes={{V(0,half,0),V(half,half,.09)}}}
                else shape={base=r.base,scale=1,boxes={{V(0,9,0),V(half,.09,half)},r.boxes[1],r.boxes[2],r.boxes[5],r.boxes[6]}} end
            end
            local obj,t=sweepVan(shape,a,a+d,V(1,1,1)*(drone and r.mesh and math.max(.81,extra) or extra),limit+.00001)
            if r.railShape then
                r.railShape.base=r.rack.WorldPivot
                local rail,time=sweepVan(r.railShape,a,a+d,V(1,1,1)*extra,(obj and t or limit)+.00001)
                if rail and (not obj or time<t) then obj,t=rail,time end
            end
            if obj and t<=limit+.00001 then
                limit=t
                hit={Position=obj.Position,Normal=obj.Normal,item=r,slot=slot,owner=owner,gen=r.id}
            end
        end
        local function target(pl,owner,kit,pose)
            local root=rootOf(pl)
            if not root or not kit or kit.dead or kit.pilot then return end
            local obj={base=pose or root.CFrame,scale=1,id=kit.life,boxes={{ZERO,V(1.18,2.6,.89)}}}
            test(obj,"user",owner)
        end
        local function visit(p,owner)
            for _,r in pairs(p.items or {}) do
                if selecting or not r.broken then test(r,r.slot,owner) end
            end
            if not drone then
                test(p.v,"v",owner)
                test(p.p,"p",owner)
                for _,rig in pairs(p==b and slots or p.parked or {}) do
                    if rig.kind<=2 then test(rig,rig.kind==1 and "v" or "p",owner) end
                end
                if selecting and p==b then
                    for _,pad in ipairs(remote.pads) do
                        local h=pad.kind==4 and 1.55 or 2.2
                        local box={base=pad.base,scale=1,id=pad.id,pad=pad,boxes={{V(0,h,0),V(h,h,h)}}}
                        test(box,"pad",owner)
                    end
                end
                local r=p.d
                if r and r.target and not r.spent then
                    local size=r.kind==4 and V(1.25,.56,1.14) or V(2.94,.76,2.5)
                    test({base=r.frame,scale=1,id=r.id,boxes={{ZERO,size}}},"d",owner)
                end
            end
        end
        visit(b,uid)
        if drone then target(user,uid,b) end
        for owner,p in pairs(scene.peers) do
            visit(p,owner)
            target(p.player,owner,p.state.kit,p.mountPose)
        end
        return hit
    end
    -- Roblox may report a solid wall tile or an avatar limb before the
    -- cosmetic sweep reaches its centre. Resolve the actual part in that case.
    function b:identify(part,h)
        if not part then return h end
        h.metal=part.Material==metal or part.Material==Enum.Material.DiamondPlate
        local function owner(p,key)
            for _,r in pairs(p.items or {}) do
                if part.Parent==r.root then
                    h.slot,h.owner,h.gen,h.item=r.slot,key,r.id,r
                    return true
                end
            end
            if p.player and p.player.Character and p.state.kit and not p.state.kit.dead and not p.state.kit.pilot and
                part.IsDescendantOf and part:IsDescendantOf(p.player.Character) then
                h.slot,h.owner,h.gen="user",key,p.state.kit.life
                return true
            end
        end
        if not owner(self,uid) then
            for key,p in pairs(scene.peers) do if owner(p,key) then break end end
        end
        return h
    end
    function b:probe(f,from,to,hit)
        return rayObjects(from,to,hit,f,f.quad and .58 or .87)
    end
    local function record(k,a,z,hit)
        b.seq=b.seq+1
        local s={n=b.seq,k=k,a=vector(a),z=vector(z)}
        if hit and hit.slot then s.s,s.u,s.j=hit.slot,hit.owner,hit.gen end
        b.hits[#b.hits+1]={s=s,t=scene.now}
        if #b.hits>6 then table.remove(b.hits,1) end
        return s
    end
    local function airborne(at)
        local floor=ground(at,2048)
        return floor and at.Y-floor.Position.Y>10
    end
    -- Buildings are owned by their creator. Resolve against that player's
    -- geometry, including near misses on terrain and neighbouring panels.
    local function structures(s,peer)
        if peer then
            if s.n<=peer.joinSeq or peer.blasts[s.n] then return false end
            peer.blasts[s.n]=true
        elseif s.n>(b.joinSeq or 0) then
            local impact={n=s.n,k=s.k,z=s.z,light=s.light}
            if s.s=="house" or s.s=="net" or s.s=="flats" or s.s=="block" or s.s=="slab" then impact.s,impact.u,impact.j=s.s,s.u,s.j end
            b.impacts[#b.impacts+1]={s=impact,t=scene.now}
            if #b.impacts>6 then table.remove(b.impacts,1) end
            scene.dirty=true
        end
        if s.u==uid and (s.s=="house" or s.s=="net" or s.s=="flats" or s.s=="block" or s.s=="slab") then
            local direct=b.items[s.j]
            if not direct or direct.slot~=s.s then return false end
        end
        local z=pos(s.z)
        for _,r in ipairs(b.order) do
            if r.parts and (r.base.Position-z).Magnitude<(r.slot=="flats" and 54 or 35) then
                fracture(r,z,scene,s.k==4 and not s.light,s.k==2)
                if r.torn then b:counts(r) end
            end
        end
        return true
    end
    local function apply(s,from)
        local z=pos(s.z)
        if s.k==2 or s.k==4 then structures(s,scene.peers[from]) end
        if s.k==2 and (s.arc or s.air) and not b.dead then
            local root=rootOf(user)
            if root and (root.Position-z).Magnitude<=7 and not workspace:Raycast(z+UP*.34,root.Position-z-UP*.34,b.ray) then down() end
        end
        if s.k==4 and not b.dead then
            local root=rootOf(user)
            local radius=s.light and 16 or 6
            -- Count the full height of the avatar even when the explosion hits soil.
            if root then
                local delta=root.Position-z
                delta=delta-UP*clamp(delta.Y,-2,2)
                if delta.Magnitude<=radius then
                    down()
                    if from==uid and user.Character then
                        local hum=user.Character:FindFirstChildOfClass("Humanoid")
                        if hum and hum.Health>0 then pcall(function() hum.Health=0 end) end
                    end
                end
            end
        end
        if s.u~=uid then return end
        local r=b.items[s.j]
        if r and r.slot==s.s and not r.broken then
            if (s.s=="wall" or s.s=="net" or s.s=="block" or s.s=="slab") and (s.k==1 or s.k==3) then
                fracture(r,z,scene,false,false,true)
                if r.torn then b:counts(r) end
                return
            end
            if b:fieldHit(r,s,z,from) then return end
        end
        if s.s=="hatch" then
            local peer=scene.peers[from]
            local actor=rootOf(peer and peer.player)
            if s.k==5 and r and r.hatch and not r.lost[r.hatch] and actor and (actor.Position-r.hatchAt.Position).Magnitude<=12 then
                r.lid=not r.lid scene.dirty=true
            end
        elseif s.s=="door" then
            local peer=scene.peers[from]
            local actor=rootOf(peer and peer.player)
            if s.k==5 and r and r.door and not r.lost[r.door] and actor and
                (actor.Position-r.hinge.Position).Magnitude<=11 then b:toggle(r) end
        elseif s.s=="user" then
            local root=rootOf(user)
            if s.k~=4 and s.j==b.life and root and (root.Position-z).Magnitude<7.5 then down() end
        elseif s.s=="d" then
            local f=remote.flight
            if f and not f.shot and remote.rig.id==s.j and (f.pos-z).Magnitude<72 then
                -- A low FPV may have descended since the firing peer sampled it.
                local peer=scene.peers[from]
                if s.k==3 and peer and not airborne(f.pos) then
                    for _,obj in pairs(peer.items or {}) do
                        if obj.slot=="auto" and (obj.base.Position-pos(s.a)).Magnitude<9 then return end
                    end
                end
                remote:intercept()
            end
        elseif s.s=="crate" and r and r.slot=="crate" and (r.base.Position-z).Magnitude<5 then
            ruin(r,user)
        elseif (s.s=="house" or s.s=="flats") and s.k==1 and r and r.slot==s.s then
            local at=r.base:PointToObjectSpace(z)
            for i,pane in ipairs(r.parts) do
                if pane.Name=="Window" and not r.lost[i] then
                    local box=r.boxes[i]
                    local d=at-box[1]
                    if abs(d.X)<=box[2].X+.04 and abs(d.Y)<=box[2].Y+.04 and abs(d.Z)<=box[2].Z+.04 then
                        local bits=r.cut or string.rep("0",#r.parts)
                        collapse(r,bits:sub(1,i-1).."1"..bits:sub(i+1),scene)
                        break
                    end
                end
            end
        elseif (s.k==2 or s.k==1 or (s.k==3 and s.s=="p")) and (s.s=="v" or s.s=="p") then
            local vehicle
            for _,obj in pairs(slots) do
                if obj.id==s.j and obj.kind==(s.s=="v" and 1 or 2) then vehicle=obj break end
            end
            if vehicle and s.s=="p" and not vehicle.hit and s.k~=2 then
                local at=vehicle.base:PointToObjectSpace(z)/vehicle.scale
                if at.Magnitude>10 then return end
                local weight=abs(at.X)>1.28 and (at.X<0 and 1 or 16) or 256
                local old=vehicle.wear or 0
                local count=math.floor(old/weight)%16
                local damage=math.min(15,count+(s.k==3 and 4 or 1))
                airframe(vehicle,old+(damage-count)*weight,b)
                scene.dirty=true
                if not (vehicle.port and vehicle.starboard) and math.floor(vehicle.wear/256)<12 and damage<12 then return end
            elseif s.k==1 then
                if vehicle and s.s=="v" and not vehicle.hit then
                    local v=vehicle.base:PointToObjectSpace(z)/vehicle.scale
                    if v.Y>3.44 and v.Y<4.96 and v.Z< -1.26 and v.Z> -4.43 then
                        local bit=abs(v.X)<2.28 and v.Z< -2.35 and 1 or abs(v.X)>=2.28 and (v.X>0 and 2 or 4)
                        if bit and math.floor((vehicle.glass or 0)/bit)%2==0 then
                            glassState(vehicle,(vehicle.glass or 0)+bit,b)
                        end
                    end
                end
                return
            end
            if vehicle and vehicle.id==s.j and (vehicle.base.Position-z).Magnitude<17 and not vehicle.hit2
                and (not vehicle.hit or s.s=="v") then
                if current()==vehicle then leave() end
                if vehicle==slots[2] then scene.glide=nil end
                scene:blast(packHit(z,UP),vehicle)
                scene.changed()
            end
        end
    end
    function b:contact(f,hit)
        local s=record(4,hit.Position,hit.Position,hit)
        if not f.quad then s.light=true end
        apply(s,uid)
    end
    local function cursor()
        local cam=workspace.CurrentCamera
        if not cam then return end
        local at=cam.ViewportSize*.5
        if input.MouseEnabled and input.MouseBehavior~=Enum.MouseBehavior.LockCenter then
            at=input:GetMouseLocation()
        end
        local ray=cam:ViewportPointToRay(at.X,at.Y)
        return ray.Origin,ray.Direction.Unit
    end
    local function pick()
        local a,d=cursor()
        if not a then return end
        local z=a+d*180
        local h=workspace:Raycast(a,z-a,b.ray)
        local hit=h and b:identify(h.Instance,{Position=h.Position,Normal=h.Normal}) or nil
        local target=rayObjects(a,z,hit,nil,.018,true)
        if target and target.slot then return target end
    end
    local function onDeck(at)
        for _,r in ipairs(b.order) do
            if r.slot=="deck" and live(r) then
                local v=r.base:PointToObjectSpace(at.Position)
                if math.max(abs(v.X),abs(v.Z))<9.5 and abs(v.Y-.28)<.7 then return r end
            end
        end
    end
    local function noDelay()
        if not b.skip then return false end
        for _,p in pairs(scene.peers) do
            if not (p.state.kit and p.state.kit.skip) then return false end
        end
        return true
    end
    local function overlap2(a,s,c,t)
        local d=a.Position-c.Position
        for _,axis in ipairs({a.RightVector,a.LookVector,c.RightVector,c.LookVector}) do
            local function extent(cf,box)
                return abs(cf.RightVector:Dot(axis))*box[1]+abs(cf.LookVector:Dot(axis))*box[2]
            end
            if abs(d:Dot(axis))>=extent(a,s)+extent(c,t)-.04 then return false end
        end
        return true
    end
    function b:previewNet()
        local a,d=cursor()
        if not a then return end
        local mode=self.build
        local h=workspace:Raycast(a,d*120,self.road)
        local root=rootOf(user)
        mode.at=nil
        local preview=self.preview
        if not h or not root or (root.Position-h.Position).Magnitude>85 then preview.root.Parent=nil return end
        local at=CF(h.Position)*A(0,mode.angle,0)
        local ok=h.Normal.Y>.82
        local house=mode.k=="house" or mode.k=="flats"
        local spec=field[mode.key]
        local width,depth=spec[1],spec[2]
        local modular=mode.k=="block" or mode.k=="slab"
        if modular and h.Instance then
            -- Snap relative to the struck panel, not the world grid. The
            -- projected half extent also fits a rotated second skin.
            local function snap(owner)
                for _,obj in pairs(owner.items or {}) do
                    if h.Instance.Parent==obj.root and (obj.slot=="block" or obj.slot=="slab") and live(obj) then
                        local base=obj.base
                        local old=field[obj.slot]
                        local normal=h.Normal
                        if normal.Y>.85 then
                            at=CF(base.Position+UP*old[3])*at.Rotation
                        elseif normal.Y<-.85 then
                            at=CF(base.Position-UP*spec[3])*at.Rotation
                        else
                            local axis=abs(normal:Dot(base.RightVector))>.9 and base.RightVector or base.LookVector
                            if axis:Dot(normal)<0 then axis=-axis end
                            local function extent(frame,box)
                                return abs(axis:Dot(frame.RightVector))*box[1]+abs(axis:Dot(frame.LookVector))*box[2]
                            end
                            at=CF(base.Position+axis*(extent(base,old)+extent(at,spec)))*at.Rotation
                        end
                        ok=true
                        return true
                    end
                end
            end
            if not snap(self) then for _,peer in pairs(scene.peers) do if snap(peer) then break end end end
        end
        local delta=at:PointToObjectSpace(root.Position)
        if house and abs(delta.X)<width+1 and abs(delta.Z)<depth+1 then ok=false end
        local function occupiedBy(p)
            for _,r in pairs(p.items or {}) do
                if live(r) then
                    local offset=at:PointToObjectSpace(r.base.Position)
                    if mode.k=="sack" and r.slot=="sack" and h.Instance==r.collider then
                        at=r.base*CF(0,spec[3],0)
                        ok=h.Normal.Y>.85
                    elseif modular and (r.slot=="block" or r.slot=="slab") then
                        local other=field[r.slot]
                        if offset.Y<spec[3]-.025 and offset.Y+other[3]>.025 and overlap2(at,spec,r.base,other) then return true end
                    elseif house and (r.slot=="house" or r.slot=="flats") then
                        local other=field[fieldKey(r.slot,r.alt)]
                        if offset.Y<spec[3] and offset.Y+other[3]>0 and overlap2(at,spec,r.base,other) then return true end
                    elseif r.slot==mode.k and abs(offset.Y)<(house and 8 or .6) then
                        local other=field[fieldKey(r.slot,r.alt)]
                        if mode.k=="net" then
                            if mode.alt==(r.alt or false) and abs(at.LookVector:Dot(r.base.LookVector))>.98
                                and abs(offset.X)<width*2-.08 and abs(offset.Z)<(mode.alt and 2*depth-.08 or .52) then return true end
                        elseif other and overlap2(at,spec,r.base,other) then return true end
                    end
                end
            end
        end
        if occupiedBy(self) then ok=false end
        for _,p in pairs(scene.peers) do if occupiedBy(p) then ok=false break end end
        if mode.k=="bird" then
            local pad=onDeck(at)
            if pad then
                at=CF(pad.base.Position+UP*.34)*A(0,mode.angle,0)
                ok=true
                for _,p in pairs(scene.peers) do
                    for _,r in pairs(p.items or {}) do
                        if r.slot=="bird" and live(r) and (r.base.Position-at.Position).Magnitude<14 then ok=false end
                    end
                end
            else ok=false end
            if self.cool and self.cool>scene.now and not noDelay() then ok=false end
        elseif house or mode.k=="deck" then
            for _,x in ipairs({-width,0,width}) do for _,z in ipairs({-depth,0,depth}) do
                local foot=ground(at*V(x,1,z),2.1)
                if not foot or foot.Normal.Y<.89 or abs(foot.Position.Y-h.Position.Y)>.42 or
                    (foot.Instance and foot.Instance.Parent and foot.Instance.Parent.Name=="TCK_Blockhouse") then ok=false end
            end end
        elseif mode.k=="net" then
            -- A sloped roof needs only one secure anchor. Allow eaves to overhang.
            local supported=0
            for _,x in ipairs({-width+.15,0,width-.15}) do
                local foot=ground(at*V(x,.45,0),1.2)
                if foot and foot.Normal.Y>.8 then supported=supported+1 end
            end
            if supported<1 then ok=false end
        end
        preview.root.Parent=workspace
        preview.root:PivotTo(at)
        if mode.valid~=ok then
            for _,p in ipairs(preview.tint) do p.Color=ok and mint or red end
            mode.valid=ok
        end
        if self.angleLabel then
            local wait=math.ceil((self.cool or 0)-scene.now)
            local reason=mode.k=="bird" and not ok and (wait>0 and not noDelay() and ("  "..wait.." s") or tr("  нужна площадка","  need pad")) or ""
            self.angleLabel.Text=string.format("%03d°    Q/R ±15°   Shift ±1°   T 0°",math.floor(math.deg(mode.angle)+.5)%360)..reason
            self.angleLabel.TextColor3=ok and mint or amber
        end
        if ok then mode.at=at end
    end
    function b:confirm()
        if not self.build or remote.inMenu or remote.unfocused or (remote.menu and remote.menu.Visible) then return end
        self:previewNet()
        local m=self.build
        if not m.at then info("Проверь место установки.","Check placement.") return end
        local r=spawnItem(m.k,m.at,m.alt)
        if not r then return end
        if m.k~="net" and m.k~="sack" and m.k~="block" and m.k~="slab" and m.k~="barricade" then self:cancelBuild() end
    end

    local function moveItem(r,at)
        if r.base==at then return end
        r.base=at
        r.root:PivotTo(at)
        scene.dirty=true
    end
    local function fieldPose(r,dt)
        if r.broken or r.slot=="bike" then return end
        if r.goal then
            local goal=r.goal
            if (r.base.Position-goal.Position).Magnitude<.002 and
                (r.base.LookVector-goal.LookVector).Magnitude<.001 and
                (r.base.UpVector-goal.UpVector).Magnitude<.001 then
                r.goal=nil
            else
                goal=r.base:Lerp(goal,1-math.exp(-dt*20))
            end
            if r.base~=goal then r.base=goal r.root:PivotTo(goal) end
        end
        if r.slot=="scout" then
            if r.launched then
                r.phase=((r.phase or 0)+dt*49)%(2*pi)
                for _,p in ipairs(r.props) do p.hub:PivotTo(r.base*p.at*A(0,r.phase*p.dir,0)) end
                r.gimbal:PivotTo(r.base*CF(0,.36,-.67)*A(r.pitch or 0,0,0))
            end
            audio:scout(r,dt,b.control==r)
        elseif r.rotor then
            local light=r.flying and scene.now%1.35<.14
            if light~=r.lit then
                r.beacon.Material=light and neon or metal
                r.lit=light
            end
            if r.flying or (r.spin or 0)>0 then
                r.spin=damp(r.spin or 0,r.flying and 31 or 0,3.8,dt)
                if not r.flying and r.spin<.02 then r.spin=0 end
                r.phase=((r.phase or 0)+dt*r.spin)%(pi*2)
                r.rotor:PivotTo(r.base*CF(birdSpec.main*r.scale)*A(0,r.phase,0))
                r.tail:PivotTo(r.base*CF(birdSpec.tail*r.scale)*A(r.phase*3,0,0))
            end
        elseif r.dish then
            r.dish:PivotTo(r.base*CF(0,6,0)*A(0,-scene.now*pi*.5,0))
        elseif r.rack and r.dir and r.dir.Magnitude>.01 then
            local at=r.base*(V(0,4.76,2.13)*r.scale)
            r.rack:PivotTo(CFrame.lookAt(at,at+r.dir)*A(.51,0,0))
        end
        if r.wheels then
            local delta=r.lastWheel and r.base.Position-r.lastWheel or ZERO
            r.lastWheel=r.base.Position
            if delta.Magnitude>.0001 or r.lastSteer~=r.steer then
                r.spin=((r.spin or 0)-delta:Dot(r.base.LookVector)/(1.17*r.scale))%(2*pi)
                for _,wheel in ipairs(r.wheels) do
                    wheel.hub:PivotTo(r.base*wheel.at*A(0,wheel.front and (r.steer or 0) or 0,0)*A(r.spin,0,0))
                end
                r.lastSteer=r.steer
            end
        end
        if r.rounds and r.drawn~=r.ammo then
            for i,round in ipairs(r.rounds) do
                round.Transparency=i<=r.ammo and 0 or 1
                local collar=round:FindFirstChild("Collar")
                if collar then collar.Transparency=round.Transparency end
                local lamp=r.indicators and r.indicators[i]
                if lamp then lamp.Color=i<=r.ammo and mint or dark end
            end
            if r.display then r.display.Text=string.format("RKT   %02d / %02d",r.ammo,birdSpec.capacity) end
            r.drawn=r.ammo
        end
    end
    local function clearHeat()
        if b.thermal then b.thermal:Destroy() b.thermal=nil end
        if b.hotView then b.hotView:Destroy() b.hotView=nil end
        b.heat={} b.afterimages={}
    end
    local function startFeed()
        if not b.console then return end
        b.blur=make("BlurEffect",workspace.CurrentCamera,{Name="Scout signal",Size=2})
        b.video=make("Frame",b.console,{Name="Downlink",Size=UDim2.fromScale(1,1),BorderSizePixel=0,
            BackgroundColor3=rgb(14,22,25),BackgroundTransparency=.9,ClipsDescendants=true,ZIndex=3})
        b.snow={}
        for i=1,84 do
            make("Frame",b.video,{Name="Scan",Size=UDim2.new(1,0,0,1),Position=UDim2.fromScale(0,i/85),
                BackgroundColor3=black,BackgroundTransparency=.89,BorderSizePixel=0,ZIndex=4})
        end
        for i=1,72 do
            b.snow[i]=make("Frame",b.video,{Name="Noise",BorderSizePixel=0,ZIndex=5,
                BackgroundColor3=i%3==0 and black or ink,Visible=false})
        end
        b.noiseAt=0 b.loss=0
    end
    local function feed(r)
        if not b.video or scene.now<b.noiseAt then return end
        b.noiseAt=scene.now+.055
        local d=r.base.Position-b.seat.root.Position
        local blocked=d.Magnitude>8 and workspace:Raycast(b.seat.root.Position,d,b.ray)
        local loss=clamp(d.Magnitude/1450+(blocked and .37 or 0)+b.speed.Magnitude*.0015,0,1)
        b.loss=damp(b.loss,loss,6,.055)
        local t=scene.now
        local glitch=math.sin(t*7.2)+math.sin(t*13.7)>1.93-b.loss*.8
        local strength=.1+b.loss*.54+(glitch and .28 or 0)
        b.blur.Size=1.5+strength*4
        b.video.BackgroundTransparency=b.thermal and .94 or .92-strength*.11
        for i,p in ipairs(b.snow) do
            local band=i<=3
            local macro=i>60
            local u=math.sin(48*t+i*17.16)*128%1
            local v=math.sin(77*t+i*9.41)*339%1
            p.Visible=not macro or glitch
            if p.Visible then
                local x,y=math.floor(u*94)/94,math.floor(v*56)/56
                p.Position=UDim2.fromScale(band and 0 or x,band and (t*.32+i*.33)%1 or y)
                p.Size=band and UDim2.new(1,0,0,math.floor(3+strength*v*34))
                    or macro and UDim2.fromScale(3/94,2/56) or UDim2.fromOffset(2+u*26*strength,1+v*2)
                p.BackgroundTransparency=clamp(1-strength*(band and .28 or macro and .41 or .72),.3,.99)
            end
        end
    end
    local function thermalOn()
        local cam=workspace.CurrentCamera
        -- The GUI viewport is composited after the world colour grade. Even
        -- bright architecture stays dark while untextured bodies stay white.
        b.thermal=make("ColorCorrectionEffect",cam,{Name="White hot",Saturation=-1,
            Contrast=-.12,Brightness=-.04,TintColor=rgb(74,77,80)})
        b.hotView=make("ViewportFrame",b.console,{Name="IR silhouettes",CurrentCamera=cam,
            Ambient=rgb(255,255,255),LightColor=black,Size=UDim2.fromScale(1,1),BackgroundTransparency=1,ZIndex=2})
        b.checkAt=0
    end
    local function observers()
        local list={}
        local players=game:GetService("Players")
        local ok,all=pcall(function() return players:GetPlayers() end)
        if ok and all then
            for _,pl in ipairs(all) do
                if pl~=user then
                    local key=tostring(pl.UserId)
                    list[key]=scene.peers[key] or {uid=key,player=pl}
                end
            end
        end
        for id,p in pairs(scene.peers) do list[id]=p end
        return list
    end
    function b:clearSignals()
        clearHeat()
        if self.marker then self.marker:Destroy() self.marker=nil end
        self.mark=nil self.link=nil
        for _,v in pairs(self.pings or {}) do
            v.dot:Destroy()
            if v.alert then v.alert:Destroy() end
        end
        self.pings={}
        if self.radarUI then self.radarUI.Visible=false end
    end
    local function visible(a,z,character)
        local d=z-a
        if d.Magnitude<.01 then return true end
        local h=workspace:Raycast(a,d,b.ray)
        return not h or (character and h.Instance and h.Instance.IsDescendantOf and h.Instance:IsDescendantOf(character)) or false
    end
    local function observe(r,p)
        local root=rootOf(p.player)
        local hum=root and p.player.Character:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health<=0 or (p.state and p.state.kit and p.state.kit.dead)
            or not r or not r.launched or r.broken then return end
        local at=r.base.Position+UP*.34
        local z=root.Position+UP*1.35
        if (z-at).Magnitude>1150 or not visible(at,z,p.player.Character) then return end
        return z,root
    end
    local function markTarget(r)
        local cam=workspace.CurrentCamera
        local best,chosen=1-.007/4^(b.zoomStep-1)
        for _,p in pairs(observers()) do
            local z=observe(r,p)
            if z then
                local score=(z-cam.CFrame.Position).Unit:Dot(cam.CFrame.LookVector)
                if score>best then best=score chosen=p end
            end
        end
        if b.marker then b.marker:Destroy() b.marker=nil end
        b.mark=chosen
        audio:one(chosen and "chime" or "relay",.82,chosen and 1.53 or .61,0,.43)
        if not chosen then info("Цель не видна","No visible target") end
        b.checkAt=0
    end
    local function track()
        if not b.thermal and not b.mark then return end
        local list=observers()
        local tracked=b.mark and list[b.mark.uid]
        if tracked and tracked.player~=b.mark.player then tracked=nil end
        local spotted
        for _,r in ipairs(b.order) do
            if r.slot=="scout" and live(r) and r.launched and tracked then
                local z,root=observe(r,tracked)
                if z then
                    spotted=root
                    if r~=b.control and (z-r.base.Position).Magnitude>.1 then
                        local d=z-r.base.Position
                        local yaw=math.atan2(-d.X,-d.Z)
                        moveItem(r,CF(r.base.Position)*A(0,yaw,0))
                        r.pitch=math.asin(clamp(d.Unit.Y,-1,1))
                    end
                end
            end
        end
        if not spotted then
            b.mark=nil
            if b.marker then b.marker:Destroy() b.marker=nil end
        elseif not b.marker or b.marker.Adornee~=spotted then
            if b.marker then b.marker:Destroy() end
            b.marker=tag(b.overlay or workspace,spotted,"Contact","◆  "..tracked.player.Name.."  ▾",rgb(255,97,77),3.7,2000)
            b.marker.AlwaysOnTop=true
        end
        if b.thermal then
            local seen={}
            local cam=workspace.CurrentCamera
            for _,p in pairs(list) do
                local char=p.player.Character
                local z,root=observe(b.control,p)
                local inside=true
                if z and cam.WorldToViewportPoint then local _,on=cam:WorldToViewportPoint(z) inside=on end
                if z and inside then
                    seen[char]=true
                    local heat=b.heat[char]
                    if not heat then
                        heat={parts={},at=root.Position,next=0}
                        b.heat[char]=heat
                        for _,part in ipairs(char:GetChildren()) do
                            if part:IsA("BasePart") and part~=root and part.Transparency<.99 then
                                local hot=piece(b.hotView,"White hot body",rgb(255,255,255),part.CFrame,part.Size,
                                    smooth,part.Name=="Head" and Enum.PartType.Ball or nil)
                                heat.parts[part]=hot
                            end
                        end
                    end
                    local moving=(root.Position-heat.at).Magnitude>.2
                    local trail=moving and scene.now>=heat.next
                    for part,hot in pairs(heat.parts) do
                        if not part.Parent then hot:Destroy() heat.parts[part]=nil
                        else
                            local clear=visible(cam.CFrame.Position,part.Position,char)
                            if trail and hot.Transparency==0 and #b.afterimages<144 and
                                (part.Name=="Head" or part.Name:find("Torso") or part.Name:find("Leg")) then
                                local ghost=piece(b.hotView,"Heat trail",ink,hot.CFrame,hot.Size,smooth,hot.Shape)
                                table.insert(b.afterimages,{p=ghost,time=scene.now,char=char})
                            end
                            hot.Transparency=clear and 0 or 1
                            hot.CFrame=part.CFrame
                        end
                    end
                    if trail then heat.next=scene.now+.105 heat.at=root.Position end
                end
            end
            for char,h in pairs(b.heat) do
                if not seen[char] then
                    for _,part in pairs(h.parts) do part:Destroy() end
                    b.heat[char]=nil
                end
            end
            for i=#b.afterimages,1,-1 do
                local t=b.afterimages[i]
                local age=(scene.now-t.time)/.56
                if age>=1 or not seen[t.char] then t.p:Destroy() table.remove(b.afterimages,i)
                else t.p.Transparency=.57+.43*age end
            end
        end
    end
    local function radarTick()
        if not b.radarUI then return end
        local radar=b.link
        b.radarUI.Visible=radar~=nil
        local seen={}
        local angle=(scene.now*pi*.5)%(pi*2)
        b.sweep.Rotation=math.deg(angle)
        if radar then
            local origin=radar.base.Position+UP*6
            local function plot(d,z,part)
                if not part or not part.Parent or z.Y<origin.Y or not visible(origin,z) then return end
                local delta=z-origin
                if delta.Magnitude>850 then return end
                local bearing=math.atan2(delta.X,-delta.Z)
                local ping=b.pings[d]
                if (angle-bearing)%(2*pi)<.27 then
                    if not ping then
                        ping={dot=make("Frame",b.radarUI,{Name="Echo",Size=UDim2.fromOffset(6,6),BackgroundColor3=mint,
                            BorderSizePixel=0,AnchorPoint=Vector2.new(.5,.5),ZIndex=12})}
                        b.pings[d]=ping
                    end
                    ping.at=scene.now
                    ping.dot.Position=UDim2.fromScale(.5+delta.X/1850,.5+delta.Z/1850)
                end
                if ping and scene.now-ping.at<=4.2 then
                    seen[d]=true
                    ping.dot.BackgroundTransparency=clamp((scene.now-ping.at)*.2,0,.8)
                    local reveal=b.station and visible(b.stationItem.base.Position+UP*3,z)
                    if reveal and not ping.alert then
                        local label
                        ping.alert,label=tag(b.overlay,part,"Air contact","!",rgb(255,52,49),2.3,1000)
                        label.TextSize=27
                    elseif not reveal and ping.alert then ping.alert:Destroy() ping.alert=nil end
                end
            end
            if remote.flight and not remote.flight.shot and remote.rig then
                plot(remote.rig,remote.flight.pos,remote.rig.body:FindFirstChildOfClass("Part"))
            end
            for _,r in ipairs(b.order) do
                if live(r) and (r.launched or r.flying) then plot(r,r.base.Position,r.core) end
            end
            for _,p in pairs(scene.peers) do
                local d=p.d
                if d and d.target and not d.spent then plot(d,d.frame.Position,d.body:FindFirstChildOfClass("Part")) end
                for _,r in pairs(p.items or {}) do
                    if live(r) and (r.launched or r.flying) then plot(r,r.base.Position,r.core) end
                end
            end
        end
        for d,ping in pairs(b.pings) do
            if not seen[d] then
                ping.dot:Destroy()
                if ping.alert then ping.alert:Destroy() end
                b.pings[d]=nil
            end
        end
    end
    function b:exitField(force)
        local r=self.control
        if not r then return end
        if r.slot=="bird" and not r.grounded and not force then
            info("Сначала приземлись","Land first") return
        end
        if self.seat then
            if r.slot=="bird" or r.slot=="battery" then self.seat.flat=r.base end
            local saved=self.seat.root.CFrame
            self:releaseSeat(self.seat)
            if r.slot=="scout" and self.seat.root.Parent then self.seat.root.CFrame=saved end
            self.seat=nil
        end
        clearHeat()
        if r.slot=="bird" then
            r.flying=false
            if r.engine then r.engine:Stop() end
            for _,n in pairs(r.needles) do
                n.part.CFrame=r.base*CF(n.pivot)*A(0,0,1.95)*CF(0,.06*r.scale,0)
            end
            if r.glass then r.glass.LocalTransparencyModifier=0 end
        end
        if r.slot=="scout" then
            audio:leaveScout(r.broken)
            if self.blur then self.blur:Destroy() self.blur=nil end
            if self.video then self.video:Destroy() self.video=nil self.snow=nil end
            for _,p in ipairs(r.root:GetDescendants()) do if p:IsA("BasePart") then p.LocalTransparencyModifier=0 end end
        end
        local c=self.savedCamera
        if c then
            c.cam.CameraType=c.mode c.cam.FieldOfView=c.fov c.cam.CFrame=c.cf c.cam.Focus=c.focus
            input.MouseBehavior=c.mouse input.MouseIconEnabled=c.icon
            self.savedCamera=nil
        end
        if r.slot=="battery" then
            self.driving=false r.steer=0
            if r.engine then r.engine:Stop() end
        end
        if self.console then self.console.Visible=false end
        self.control=nil self.trigger=nil self.lockPoint=nil self.armed=false self.pressed=nil
        self.speed=ZERO self.zoomStep=1
        scene.dirty=true
    end
    local function enter(r)
        local char,hum,root=avatar()
        local cam=workspace.CurrentCamera
        if not cam or not root or b.dead or b.ride or b.station or current() or remote.flight or r.broken then return end
        b:off() b:cancelBuild()
        b.control=r b.speed=ZERO b.zoomStep=1 b.heat={}
        b.savedCamera={cam=cam,cf=cam.CFrame,focus=cam.Focus,mode=cam.CameraType,fov=cam.FieldOfView,mouse=input.MouseBehavior,icon=input.MouseIconEnabled}
        b.seat=sit(r,char,hum,root)
        b.seat.flat=root.CFrame
        b.yaw=math.atan2(-r.base.LookVector.X,-r.base.LookVector.Z)
        b.pitch=r.pitch or (r.slot=="bird" and -.1 or 0)
        b.third=false
        if r.slot=="bird" then
            r.flying=true r.grounded=true b.seat.clearance=4.95*r.scale
            if not r.engine then
                r.engine=make("Sound",r.core,{Name="Turbine",SoundId="rbxassetid://"..sounds.propeller[1],
                    Looped=true,Volume=audio.volume*.34,PlaybackSpeed=.61,RollOffMinDistance=14,RollOffMaxDistance=135})
            end
            r.engine:Play()
        elseif r.slot=="scout" then
            startFeed()
            if r.launched then
                audio:one("chime",.57,1.28,0,.38)
            else
                audio:one("launch",.39,1.45,0,.64)
                local clear=workspace:Raycast(r.base.Position+UP*.4,UP*4,b.ray)
                if not clear then moveItem(r,r.base+UP*4) end
            end
            r.launched=true
            for _,p in ipairs(r.root:GetDescendants()) do if p:IsA("BasePart") then p.LocalTransparencyModifier=1 end end
        else
            b.center=r.base.Position b.mapHeight=180 b.mapGoal=180 b.driving=false
            b.seat.clearance=4.46*r.scale
            if not r.engine then
                r.engine=make("Sound",r.core,{Name="Truck engine",SoundId="rbxassetid://"..sounds.bikeEngine[1],
                    Looped=true,Volume=0,PlaybackSpeed=.57,RollOffMinDistance=9,RollOffMaxDistance=105})
            end
        end
        cam.CameraType=Enum.CameraType.Scriptable
        cam.FieldOfView=65
        if b.console then b.console.Visible=true end
        if api.SetMenuVisibleInstant then api:SetMenuVisibleInstant(false) end
        audio:one("relay",.8,1)
        scene.dirty=true
    end
    function b:fieldHit(r,s,z,from)
        if s.k==5 or (r.base.Position-z).Magnitude>21 then return false end
        if r.slot=="bird" then
            local hit=r.base:PointToObjectSpace(z)/r.scale
            local actor=b.control==r
            if s.k==1 and hit.Z< -3 and hit.Y>2.42 and hit.Y<4.2 and abs(hit.X)<1.86 then
                if not r.cracked then r.cracked=true b:shatter(r.glass) r.glass.Transparency=.88 end
                local a=pos(s.a)
                local pilot=r.base*(birdSpec.seat*r.scale+UP*.94)
                if actor and (z-a).Magnitude>.01 then
                    local dir=(z-a).Unit
                    if (pilot-z-dir*math.max(0,(pilot-z):Dot(dir))).Magnitude<.96 then
                        ruin(r,user) down() return true
                    end
                end
            end
            r.damage=r.damage+(s.k==1 and 13 or s.k==3 and 40 or 260)
            scene.dirty=true
            if r.damage>=520 then
                local at=r.base.Position
                ruin(r,user) scene:blast(packHit(at,UP))
                if actor then down() end
            end
            return true
        elseif r.slot=="scout" then
            ruin(r,user) b.checkAt=0 return true
        elseif r.slot=="sack" then
            r.wear=(r.wear or 0)+(s.k==1 and 1 or s.k==3 and 3 or 8)
            if r.wear>=8 then ruin(r,user) end
            return true
        end
    end
    local function boom(a,z,arc,hit)
        local shot=record(2,a,z,hit)
        shot.arc=arc shot.air=not arc or nil
        trace(a,z,2,function()
            apply(shot,uid)
            scene:blast(packHit(z,UP))
        end,arc)
    end
    local function fireRack()
        local r=b.control
        if b.driving or not b.lockPoint or not r or r.slot~="battery" or r.ammo<1 or scene.now<(r.next or 0) then return end
        local a=r.rounds[r.ammo].CFrame*V(3.41*r.scale,0,0)
        local z=b.lockPoint
        if (z-a).Magnitude>850 then return end
        local arc=math.min(118,(a-z).Magnitude*.24)
        local prev=a
        local contact
        for i=1,28 do
            local t=i/28
            local q=a:Lerp(z,t)+UP*(4*arc*t*(1-t))
            local h=workspace:Raycast(prev,q-prev,b.ray)
            local hit=h and b:identify(h.Instance,{Position=h.Position,Normal=h.Normal}) or nil
            contact=rayObjects(prev,q,hit,nil,0)
            if contact then z=contact.Position arc=arc*t*t break end
            prev=q
        end
        r.next=scene.now+.23 r.ammo=r.ammo-1
        boom(a,z,arc,contact)
    end
    local function trigger()
        local r=b.control
        if not r or remote.inMenu or remote.unfocused or (remote.menu and remote.menu.Visible) then return end
        if r.slot=="battery" then
            if b.driving then return end
            local a,d=cursor()
            if not a then return end
            local hit=workspace:Raycast(a,d*1800,b.ray)
            if not hit then return end
            local delta=hit.Position-r.base.Position
            if delta.Magnitude>832 or delta.Magnitude<18 then
                info("Дальность 18–832","Range 18–832") return
            end
            b.lockPoint=hit.Position
            local flat=V(delta.X,0,delta.Z)
            if flat.Magnitude>.1 then r.dir=flat.Unit end
            fieldPose(r,0)
            audio:one("relay",.7,1.3)
        elseif r.slot=="bird" then b.pressed=true
        else markTarget(r) end
    end
    function b:fieldKey(key)
        local K=Enum.KeyCode
        local r=self.control
        if key==K.X or key==K.E then self:exitField()
        elseif r.slot=="battery" then
            if key==K.C then
                self.driving=not self.driving
                self.lockPoint=nil self.center=r.base.Position
                self.seat.velocity=0 r.steer=0 r.dir=r.base.LookVector
                if self.driving then r.engine:Play() else r.engine:Stop() end
                audio:one("latch",.8,1)
            elseif key==K.R then fireRack()
            elseif key==K.Z then self.mapGoal=self.mapGoal<300 and 430 or self.mapGoal<700 and 900 or 180
            elseif key==K.Minus then self.mapGoal=math.min(1200,self.mapGoal*1.35)
            elseif key==K.Equals then self.mapGoal=math.max(75,self.mapGoal/1.35) end
        elseif r.slot=="bird" then
            if key==K.C then self.third=not self.third
            elseif key==K.One or key==K.R then self.armed=not self.armed end
        elseif key==K.T then
            if self.thermal then clearHeat() else thermalOn() end
            audio:one("relay",.69,self.thermal and 1.47 or .86,0,.31)
        elseif key==K.M then markTarget(r)
        elseif key==K.Z then
            self.zoomStep=self.zoomStep%4+1
            audio:one("click",.84,.77+.21*self.zoomStep,0,.21)
        end
        return true
    end
    local function overlay(r,cam)
        if not b.console then return end
        local battery=r.slot=="battery"
        local bird=r.slot=="bird"
        b.rackPanel.Visible=battery and not b.driving
        b.reticle.Visible=not battery b.reticle.Parent.Visible=not battery
        local fmt=string.format
        if battery then
            if b.driving then
                b.header.Text=tr("КАТЮША   /   ВОЖДЕНИЕ","KATYUSHA   /   DRIVE")
                b.telemetry.Text=fmt("%03d km/h    •    %02d / 16",math.floor(abs(b.seat.velocity)*1.008),r.ammo)
                b.hint.Text=tr("WASD  ехать    Пробел  тормоз    C  карта    X  выход","WASD  drive    Space  brake    C  map    X  exit")
                return
            end
            local target=b.lockPoint
            local delta=(target or r.base.Position)-r.base.Position
            local az=math.deg(math.atan2(delta.X,-delta.Z))%360
            b.header.Text=tr("КАТЮША   /   ПЛАНШЕТ","KATYUSHA   /   MAP")..fmt("      %02d / 16",r.ammo)
            b.telemetry.Text=target and fmt("AZ   %03d°    •    %03d m    •    %.1f s",math.floor(az),math.floor(delta.Magnitude*.28),clamp(delta.Magnitude/195,.09,3.8)) or tr("ВЫБЕРИ ТОЧКУ","SELECT TARGET")
            b.hint.Text=tr("C ехать   ЛКМ цель   R пуск   WASD карта   Z/± зум   X выход","C drive   LMB aim   R fire   WASD pan   Z/± zoom   X exit")
            for i,v in ipairs(b.cells) do v.BackgroundColor3=i<=r.ammo and mint or rgb(56,74,78) end
            b.pin.Visible=false
            if target and cam.WorldToViewportPoint then
                local px,ok=cam:WorldToViewportPoint(target)
                b.pin.Visible=ok
                b.pin.Position=UDim2.fromOffset(px.X,px.Y)
            end
        else
            local count=bird and fmt("%02d / %d  •  %d%%",r.ammo,birdSpec.capacity,math.ceil((520-r.damage)/5.2)) or
                ((b.thermal and "IR  WHOT" or "EO").."   ×"..2^(b.zoomStep-1))
            b.header.Text=(bird and "LITTLE BIRD   /   " or "UAV   /   ")..count
            b.telemetry.Text=fmt("HDG %03d°    ALT %03d m    %03d km/h",math.floor(math.deg(-b.yaw)%360),math.floor((b.alt or 0)*.28),math.floor(b.speed.Magnitude*1.008))
            b.hint.Text=bird and ((b.armed and "ROCKETS" or "SAFE")..tr("   1  ракеты    ЛКМ  огонь    C  вид    E  выход","   1  arm   LMB  fire   C  view   E  exit"))
                or tr("T  тепло    Z  зум    M  метка    X  выход","T  IR    Z  zoom    M  mark    X  exit")
            b.reticle.Parent.Visible=not battery
            b.reticle.TextColor3=bird and b.armed and amber or mint
        end
    end

    local function flyField(r,cam,dt,paused,gas,side,lift)
        local bird=r.slot=="bird"
        local delta=paused and ZERO or input:GetMouseDelta()
        local zoom=bird and 1 or 2^(b.zoomStep-1)
        b.yaw=b.yaw-clamp(delta.X,-200,200)*.0032/zoom
        b.pitch=clamp(b.pitch-clamp(delta.Y,-200,200)*.003/zoom,bird and -1.16 or -1.54,1.22)
        local flat=A(0,b.yaw,0)
        local dir=flat*A(b.pitch,0,0)
        local drive=flat.LookVector*gas+flat.RightVector*side
        if drive.Magnitude>1 then drive=drive.Unit end
        local v=drive*(bird and 90 or 56)+UP*lift*(bird and 29 or 49)
        b.speed=b.speed:Lerp(v,1-math.exp(-dt*(bird and 3.6 or 6)))
        local prev=r.base.Position
        local p=prev+b.speed*dt
        local height=bird and 2.71*r.scale or .61
        local size=bird and V(4.5,4.52,7.15)*r.scale or V(1.7,.74,1.7)
        local drift=p-prev
        if drift.Magnitude>.001 then
            local wall=workspace:Blockcast(CF(prev+UP*height)*flat,size,drift,b.ray)
            if wall and wall.Normal.Y<.65 then p=prev b.speed=ZERO end
        end
        local floor=ground(p+UP*1.35,3000)
        local floorY=floor and floor.Position.Y or workspace.FallenPartsDestroyHeight+50
        p=V(p.X,clamp(p.Y,floorY+(bird and .06 or .15),math.max(floorY+1,(r.originY or prev.Y)+(bird and 425 or 900))),p.Z)
        r.originY=r.originY or prev.Y
        b.alt=p.Y-floorY
        r.grounded=b.alt<.36 and abs(b.speed.Y)<7 or (b.alt<.16 and lift<=0)
        if r.grounded and b.speed.Y<0 then b.speed=V(b.speed.X,0,b.speed.Z) end
        local bank=bird and not r.grounded and -.16*b.speed:Dot(flat.RightVector)/90 or 0
        local tilt=bird and not r.grounded and -.12*b.speed:Dot(flat.LookVector)/90 or 0
        moveItem(r,CF(p)*flat*A(tilt,0,bank))
        if bird then
            local seat=b.seat
            r.engine.Volume=audio.volume*.34
            r.engine.PlaybackSpeed=.58+math.min(.52,(r.spin or 0)*.009+b.speed.Magnitude*.002)
            seat.root.CFrame=r.base*CF(birdSpec.seat*r.scale)
            seat.hum.Sit=true seat.hum.Jump=false
            seat.flat=r.base
            -- Left dial shows airspeed, right dial height above the ground.
            for q,n in pairs(r.needles) do
                local fraction=clamp(q<0 and b.speed.Magnitude/95 or b.alt/425,0,1)
                n.part.CFrame=r.base*CF(n.pivot)*A(0,0,1.95-3.9*fraction)*CF(0,.06*r.scale,0)
            end
            r.glass.LocalTransparencyModifier=b.third and 0 or .78
            -- Ease forward past the instrument coaming for steep aim.
            local look=b.pitch-tilt
            local lean=clamp(math.max(-look-.17,look-.33)*3.3,0,1)
            local eye=r.base*((birdSpec.eye-V(0,0,2.83*lean*lean*(3-2*lean)))*r.scale)
            if b.third then eye=clearEye({ray=b.ray},p+UP*(3*r.scale),(-dir.LookVector*18+UP*4)*r.scale) end
            cam.CFrame=CF(eye)*dir
            if (b.trigger or b.pressed) and not paused and b.armed and b.alt>1 and r.ammo>0 and scene.now>=(r.next or 0) then
                local a=r.rounds[r.ammo].Position
                local function cast(from,z)
                    local h=workspace:Raycast(from,z-from,b.ray)
                    return rayObjects(from,z,h and b:identify(h.Instance,{Position=h.Position,Normal=h.Normal}) or nil,nil,0)
                end
                local endPoint=eye+dir.LookVector*770
                local aim=cast(eye,endPoint)
                local hit=cast(a,aim and aim.Position or endPoint) or aim
                boom(a,hit and hit.Position or endPoint,nil,hit)
                r.next=scene.now+.255 r.ammo=r.ammo-1
            end
            b.pressed=nil
        else
            r.pitch=b.pitch
            cam.CFrame=CF(p+UP*.34)*dir
            cam.FieldOfView=damp(cam.FieldOfView,math.deg(2*math.atan(math.tan(math.rad(32.5))/zoom)),18,dt)
            feed(r)
        end
        cam.Focus=cam.CFrame*CF(0,0,-36)
    end
    local function service()
        local pad=b.service
        local _,r=total("bird")
        if not pad then return end
        if pad.broken or not r or onDeck(r.base)~=pad or r.ammo>=birdSpec.capacity or (r.flying and not r.grounded) then
            if pad.stock and not pad.broken then pad.stock.Text="E   •   70 mm" end
            b.service=nil return
        end
        if scene.now>=b.refill then
            r.ammo=r.ammo+1 b.refill=b.refill+15 scene.dirty=true
            audio:one("latch",.8,1)
        end
        pad.stock.Text=string.format("%02d / %d   •   %02d s",r.ammo,birdSpec.capacity,math.ceil(b.refill-scene.now))
    end
    local function driveTruck(r,cam,dt,gas,side,brake)
        local m=b.seat
        local remaining=math.min(dt,.16)
        while remaining>.00001 do
            local step=math.min(remaining,1/45)
            remaining=remaining-step
            local speed=m.velocity
            local target=brake and 0 or gas*(gas<0 and 12 or 43)
            local rate=(brake or gas*speed<0) and 48 or gas==0 and 13 or 19
            speed=speed+clamp(target-speed,-rate*step,rate*step)
            r.steer=damp(r.steer or 0,-side*.56/(1+(speed/32)^2),7,step)
            local ds=speed*step
            if abs(ds)>.00001 then
                local yaw=m.yaw+ds*math.tan(r.steer)/(7.4*r.scale)
                local dir=A(0,yaw,0).LookVector
                local at=r.base.Position+dir*ds
                local floor=ground(at+UP*1.8,3.8)
                local sign=ds>0 and 1 or -1
                local wall=workspace:Blockcast(r.base*CF(V(0,3,-sign*5.69)*r.scale),V(6.32,4.7,.45)*r.scale,dir*(ds+sign*.41*r.scale),b.road)
                if floor and floor.Normal.Y>.76 and abs(floor.Position.Y-r.base.Position.Y)<.95 and
                    not (wall and abs(wall.Normal.Y)<.7) then
                    local forward=dir-floor.Normal*dir:Dot(floor.Normal)
                    m.yaw=yaw
                    moveItem(r,CFrame.lookAt(floor.Position,floor.Position+forward,floor.Normal))
                    r.dir=r.base.LookVector
                else speed=0 end
            end
            m.velocity=speed
        end
        r.engine.PlaybackSpeed=.55+abs(m.velocity)*.019
        r.engine.Volume=audio.volume*(.28+abs(m.velocity)*.008)
        local focus=r.base*(V(0,3.48,-1)*r.scale)
        local eye=clearEye({ray=b.ray},focus,(-A(0,m.yaw,0).LookVector*21+UP*8)*r.scale)
        cam.CFrame=CFrame.lookAt(eye,focus)
        cam.Focus=CF(focus)
    end
    local function support(r,dt)
        local at=r.base.Position
        local floor=ground(at+UP*.16,1024)
        if not floor then
            if at.Y<workspace.FallenPartsDestroyHeight+8 then ruin(r,user) return end
        elseif at.Y-floor.Position.Y<.008 then r.drop=0 return end
        r.drop=math.min(85,(r.drop or 0)+dt*65)
        local y=math.max(floor and floor.Position.Y or at.Y-100,at.Y-dt*r.drop)
        local frame=CF(at.X,y,at.Z)*r.base.Rotation
        if r.slot=="bike" then bikePose(r,frame) scene.dirty=true else moveItem(r,frame) end
    end
    -- Propagate support through modular rows, including a parallel second
    -- layer. Rebuild only on the owner, with terrain queried below each row.
    local function foundations(dt)
        local blocks,queue,links,held,cells={},{},{},{},{}
        for _,r in ipairs(b.order) do
            if (r.slot=="block" or r.slot=="slab") and live(r) then
                links[r]={}
                local spec=field[r.slot]
                local base=r.base
                -- A candidate pair cannot be farther than 5.4 studs apart.
                -- Hash horizontal positions so disjoint builds skip the SAT.
                local cx,cz=math.floor(base.Position.X/5.5),math.floor(base.Position.Z/5.5)
                for x=cx-1,cx+1 do
                    for z=cz-1,cz+1 do
                        local cell=cells[x*1000000+z]
                        if cell then
                            for _,other in ipairs(cell) do
                                local dy=other.base.Position.Y-base.Position.Y
                                local os=field[other.slot]
                                if dy<=spec[3]+.025 and dy+os[3]>=-.025 and
                                    (other.base.Position-base.Position).Magnitude<5.4 then
                                    local function spans(frame,axis,sz)
                                        return abs(frame.RightVector:Dot(axis))*sz[1]+abs(frame.LookVector:Dot(axis))*sz[2]
                                    end
                                    local diff=other.base.Position-base.Position
                                    local connected=true
                                    local edge=abs(dy-spec[3])<.025 or abs(dy+os[3])<.025
                                    for _,axis in ipairs({base.RightVector,base.LookVector,other.base.RightVector,other.base.LookVector}) do
                                        if abs(diff:Dot(axis))>spans(base,axis,spec)+spans(other.base,axis,os)+(edge and -.04 or .02) then
                                            connected=false break
                                        end
                                    end
                                    if connected then
                                        if dy>=-.03 then table.insert(links[r],other) end
                                        if dy<=.03 then table.insert(links[other],r) end
                                    end
                                end
                            end
                        end
                    end
                end
                local key=cx*1000000+cz
                if not cells[key] then cells[key]={} end
                table.insert(cells[key],r)
                blocks[#blocks+1]=r
                for _,x in ipairs({0,-1.28,1.28}) do
                    local foot=ground(base*V(x,.04,0),.09)
                    local parent=foot and foot.Instance and foot.Instance.Parent
                    if foot and (not parent or (parent.Name~="TCK_block" and parent.Name~="TCK_slab")) then
                        held[r]=true queue[#queue+1]=r break
                    end
                end
            end
        end
        local i=1
        while i<=#queue do
            for _,r in ipairs(links[queue[i]]) do
                if not held[r] then held[r]=true queue[#queue+1]=r end
            end
            i=i+1
        end
        table.sort(blocks,function(a,b) return a.base.Position.Y<b.base.Position.Y end)
        for _,r in ipairs(blocks) do
            if held[r] then r.drop=0 else support(r,dt) end
        end
    end
    function b:fieldStep(dt)
        service()
        self.gravity=(self.gravity or 0)+dt
        local step=self.gravity>=.065 and self.gravity
        if step then self.gravity=0 foundations(step) end
        for _,r in ipairs(self.order) do
            if live(r) then
                if r.slot=="sack" or (r.slot=="scout" and not r.launched) then support(r,dt)
                elseif step and (r.slot=="crate" or r.slot=="lamp" or r.slot=="scope" or r.slot=="tower" or
                    r.slot=="barricade" or r.slot=="battery" or r.slot=="gun" or r.slot=="auto"
                    or r.slot=="deck" or (r.slot=="bike" and r~=self.rideItem)) then support(r,step) end
                if r.slot=="bird" and not r.flying and not onDeck(r.base) then support(r,dt) end
                if r.slot=="net" and scene.now>=(r.check or 0) then
                    r.check=scene.now+.4
                    local anchored
                    for _,x in ipairs({-8.76,0,8.76}) do
                        if ground(r.base*V(x,.45,0),1.25) then anchored=true break end
                    end
                    if not anchored then collapse(r,string.rep("1",#r.parts),scene) self:counts(r) end
                end
                fieldPose(r,dt)
            end
        end
        if scene.now>=(self.checkAt or 0) then
            self.checkAt=scene.now+.08
            track() radarTick()
        end
        local r=self.control
        if not r then return end
        local cam=workspace.CurrentCamera
        if r.broken or self.dead or not self.seat or away(self.seat.root) or self.seat.hum.Health<=0 or cam~=self.savedCamera.cam then
            self:exitField(true) return
        end
        local paused=remote.inMenu or remote.unfocused or input:GetFocusedTextBox() or (remote.menu and remote.menu.Visible)
        if paused then self.trigger=nil self.pressed=nil end
        local function key(k) return not paused and input:IsKeyDown(k) and 1 or 0 end
        local K=Enum.KeyCode
        local gas,side,lift=key(K.W)-key(K.S),key(K.D)-key(K.A),key(K.Space)-key(K.LeftControl)
        local free=paused or (r.slot=="battery" and not self.driving)
        input.MouseBehavior=free and Enum.MouseBehavior.Default or Enum.MouseBehavior.LockCenter
        input.MouseIconEnabled=free and true or false
        if r.slot=="battery" then
            local seat=self.seat
            if self.driving then
                driveTruck(r,cam,dt,gas,side,paused or key(K.Space)>0)
            else
                self.mapHeight=damp(self.mapHeight,self.mapGoal,11,dt)
                local center=self.center+V(side,0,-gas)*dt*self.mapHeight*.72
                if (center-r.base.Position).Magnitude<810 then self.center=center end
                cam.CFrame=CF(self.center+UP*self.mapHeight)*A(-pi/2,0,0)
                cam.Focus=CF(self.center)
            end
            seat.root.CFrame=r.base*CF(V(-1.03,3.08,-2.16)*r.scale)
            seat.hum.Sit=true seat.hum.Jump=false seat.flat=r.base
        else flyField(r,cam,dt,paused,gas,side,lift) end
        overlay(r,cam)
    end
    local function enterScout(index)
        if b.control or b.station or b.ride then return end
        for _,r in ipairs(b.order) do
            if r.slot=="scout" and live(r) then
                index=index-1
                if index==0 then enter(r) return end
            end
        end
        info("Сначала поставь разведчик","Deploy a scout first")
    end
    local function interactField(r,action)
        if action=="crate" then
            b.rockets=5 b.ammo=30
            if b.w==1 then b.reload=nil end
            audio:one("latch",.8,1) info("РПГ  5 / 5   •   АК  30 / 30","RPG  5 / 5   •   AK  30 / 30")
        elseif action=="scope" then
            if b.link==r then b.link=nil else b.link=r end
            b.checkAt=0
        elseif action=="deck" then
            local _,bird=total("bird")
            if not bird or onDeck(bird.base)~=r or bird.flying then info("Посади вертолёт на площадку","Land on the pad")
            elseif bird.ammo>=birdSpec.capacity then info("Боекомплект полный","Already full")
            elseif b.service~=r then b.service=r b.refill=scene.now+15 info("Пополнение • 15 с за ракету","Reload • 15 s per rocket") end
        elseif action=="bird" or action=="scout" or action=="battery" then enter(r)
        else return false end
        return true
    end
    function b:nearItem()
        local root=rootOf(user)
        if not root or self.control or self.dead or self.build or remote.flight or remote.open or current() then return end
        local best,owner,distance,action=nil,nil,10.6
        local function check(p,key,r,point,name,max)
            local dist=(root.Position-point).Magnitude
            if dist>=distance or dist>max then return end
            local wall=workspace:Raycast(root.Position,point-root.Position,self.road)
            if not wall or (wall.Instance and wall.Instance.Parent==r.root and (wall.Position-point).Magnitude<3.6) then
                best,owner,distance,action=r,key,dist,name
            end
        end
        local function visit(p,key)
            for _,r in pairs(p.items or {}) do
                if r.hatch and not r.lost[r.hatch] then check(p,key,r,r.hatchAt.Position,"hatch",10.5) end
                if r.door and not r.lost[r.door] then check(p,key,r,r.hinge.Position,"door",7) end
                if key==uid and live(r) then
                    local k=r.slot
                    if k=="deck" then check(p,key,r,r.supply.Position,k,6)
                    elseif k=="gun" or k=="bike" or k=="bird" or k=="scope" or k=="scout" or k=="crate" or k=="battery" then
                        check(p,key,r,r.base.Position+UP*2,k,k=="bird" and 10 or k=="battery" and 8*r.scale or 8.5)
                    end
                end
            end
        end
        visit(self,uid)
        for key,p in pairs(scene.peers) do visit(p,key) end
        return best,owner,action
    end

    function b:interact()
        local r,owner,action=self:nearItem()
        if not r then return false end
        if interactField(r,action) then return true end
        if action=="hatch" then
            if owner==uid then r.lid=not r.lid scene.dirty=true
            else record(5,r.hatchAt.Position,r.hatchAt.Position,{slot="hatch",owner=owner,gen=r.id}) end
            audio:one("door",.7,1.12)
        elseif r.door then
            if owner==uid then self:toggle(r)
            else
                record(5,r.hinge.Position,r.hinge.Position,{slot="door",owner=owner,gen=r.id})
            end
        elseif r.slot=="bike" then
            local char,hum,root=avatar()
            if not root then return false end
            self.rideItem=r
            self.ride=sit(r,char,hum,root)
            audio:one("ignition",.84,1.4)
        else
            self.stationItem=r
            self:equip(3)
            if not self.station then self.stationItem=nil end
        end
        return true
    end
    local function reload()
        if b.reload or b.w==0 or b.w==2 or (b.w==3 and b.stationItem.ammo>=60) then return end
        if b.w==1 and b.ammo>=30 then return end
        b.reload=scene.now
        b.duration=b.w==1 and 1.52 or 4.65
        audio:one("latch",.89,.94)
        audio:one("relay",.79,1.03,b.duration-.3)
    end
    local function shoot(cam,root)
        local k=b.w
        if k==0 or b.reload or scene.now<b.next or (k==2 and (b.rockets<1 or scene.now<(b.ready or 0))) then return end
        if (k==3 and b.stationItem.ammo<=0) or k==1 and b.ammo<=0 then reload() return end
        -- The reticle is in viewport space. A camera ray picks the point. The
        -- muzzle ray only shortens the shot if there is intervening cover.
        local viewport=cam.ViewportSize
        local ray=cam:ViewportPointToRay(viewport.X*.5,viewport.Y*.5)
        local origin,dir=ray.Origin,ray.Direction.Unit
        if k~=2 and b.lastShot and scene.now-b.lastShot<.3 then
            local angle=math.random()*2*pi
            local spread=(k==3 and .002 or .0035)*(1-.8*(b.ads or 0))*math.sqrt(math.random())
            dir=(dir+(cam.CFrame.RightVector*math.cos(angle)+cam.CFrame.UpVector*math.sin(angle))*spread).Unit
        end
        b.lastShot=scene.now
        local range=k==2 and 660 or 880
        b.ray.FilterDescendantsInstances={user.Character}
        local function cast(a,z)
            if (z-a).Magnitude<.001 then return end
            local h=workspace:Raycast(a,z-a,b.ray)
            local surface=h and b:identify(h.Instance,{Position=h.Position,Normal=h.Normal}) or nil
            return rayObjects(a,z,surface,nil,0)
        end
        local endPoint=origin+dir*range
        local aimHit=cast(origin,endPoint)
        if aimHit then endPoint=aimHit.Position end
        local muzzle
        if k==3 then
            b.barrel=not b.barrel
            muzzle=b.stationItem.firePose*V(b.barrel and -.539 or .539,.138,-4.77)
        else
            muzzle=b.held.muzzle
        end
        -- A long barrel must not skip a wall when pushed through it.
        local breech=k==3 and b.stationItem.base.Position+UP*3 or root.Position+UP*.75
        local hit=cast(breech,muzzle) or cast(muzzle,endPoint) or aimHit
        local z=hit and hit.Position or endPoint
        local shot=record(k,muzzle,z,hit)
        if hit then b.impactPoint=z b.impactAt=scene.now end
        trace(muzzle,z,k,function()
            if hit and hit.slot then b.hitAt=scene.now end
            if hit and k==2 then b.impactPoint=z b.impactAt=scene.now end
            apply(shot,uid)
            if k==2 and shot.s~="v" and shot.s~="p" then scene:blast(packHit(z,UP)) end
        end,nil,k==1 and b.held or nil,hit)
        b.kick=1
        b.next=scene.now+(k==3 and .083 or .106)
        if k==1 then
            b.ammo=b.ammo-1
            local recoil=(1-.48*(b.ads or 0))
            b.punch=math.min(.065,(b.punch or 0)+.023*recoil)
            b.drift=(math.random()-.5)*.014*recoil
        end
        if k==3 then
            b.stationItem.ammo=b.stationItem.ammo-1
            if b.stationItem.ammo==0 then reload() end
        end
        if k==2 then
            b.rockets=b.rockets-1
            b.ready=scene.now+4.5
            if b.rockets>0 then b.reload=scene.now b.duration=4.5 end
            b.fire=false
        elseif k==1 and b.ammo==0 then reload() end
    end
    local function gunPose(g,dir,kick)
        local at=g.base.Position+UP*3
        g.dir=dir
        g.firePose=CFrame.lookAt(at,at+dir)*CF(0,0,kick*.25)
        g.head:PivotTo(g.firePose)
        if g.seat then
            local yaw=math.atan2(-dir.X,-dir.Z)
            g.platform=CF(g.base.Position)*A(0,yaw,0)
            g.seat:PivotTo(g.platform)
        end
    end
    local function handPose(root,dir,kind)
        local char=root.Parent
        local hand=char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm")
        local grip=hand and hand:FindFirstChild("RightGripAttachment")
        local at=grip and grip.WorldPosition or (hand and hand.CFrame*V(0,-hand.Size.Y*.38,0))
        if not at then at=root.CFrame*V(.83,.46,-1.23) end
        return CFrame.lookAt(at,at+dir)*CF(0,.245,kind==1 and -.322 or .17)
    end
    local function packMask(r)
        if not r.cut then return end
        if r.lastMask~=r.cut then
            local out={}
            for i=1,#r.cut,4 do
                local digit=tonumber((r.cut:sub(i,i+3).."000"):sub(1,4),2)
                out[#out+1]=string.format("%x",digit)
            end
            r.packed,r.lastMask=table.concat(out),r.cut
        end
        return r.packed
    end
    local function unpackMask(c)
        return (c:gsub(".",function(d)
            local n=tonumber(d,16)
            local t=""
            for i=3,0,-1 do t=t..(math.floor(n/2^i)%2==1 and "1" or "0") end
            return t
        end))
    end
    -- Compact above 16 KiB to keep normal layouts inside the old budget.
    -- A heavily damaged 240-object layout may use the 7.6 ceiling of 40 KiB.
    -- Each fixed-width digit carries six bits. Damage maps have a separate length.
    function b:compact(items)
        local alpha="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_"
        local codes={bike="b",auto="a",gun="g",house="h",net="n",crate="c",scout="s",bird="f",deck="d",
            battery="k",block="u",slab="y",flats="e",wall="w",sack="p",scope="r",lamp="l",tower="t",bridge="j",ramp="m",barricade="v"}
        local out={}
        local function put(n,width)
            for i=0,width-1 do
                local digit=math.floor(n/64^i)%64+1
                out[#out+1]=alpha:sub(digit,digit)
            end
        end
        for _,o in ipairs(items) do
            out[#out+1]=codes[o.k]
            put(o.i,5)
            put((o.alt and 1 or 0)+(o.x and 2 or 0)+(o.o and 4 or 0)+(o.lid and 8 or 0)
                +(o.air and 16 or 0)+(o.crack and 32 or 0),1)
            for j,n in ipairs(o.f) do put(math.floor(n*1000+.5)+(j<=3 and 1000000000 or 7000),j<=3 and 6 or 3) end
            if o.k=="bike" then put(math.floor((o.t or 0)*100+.5)+70,2) end
            if o.k=="battery" or o.k=="bird" then put(o.ammo,1) end
            if o.k=="auto" or o.k=="battery" then
                for _,n in ipairs(o.d or {0,0,-1}) do put(math.floor(n*100+.5)+100,2) end
            end
            if o.k=="house" or o.k=="net" or o.k=="wall" or o.k=="flats" or o.k=="block" or o.k=="slab" then
                local c=o.c or ""
                put(#c,2)
                for j=1,#c,3 do put(tonumber((c:sub(j,j+2).."00"):sub(1,3),16),2) end
            end
        end
        return table.concat(out)
    end

    function b:state()
        local k={life=self.life,w=self.w,dead=self.dead~=nil,seq=self.seq,v=73,build=76,skip=self.skip or nil}
        if self.control and self.control.slot=="bird" then k.pilot=self.control.id end
        if self.dir and self.w>0 then k.aim=vector(self.dir) end
        if self.reload then k.reload=round(clamp((scene.now-self.reload)/self.duration,0,1)) end
        k.riding=self.rideItem and self.rideItem.id
        k.mount=self.station and self.stationItem.id or nil
        if #self.order>0 then
            -- A changing vehicle or aim should not resend dozens of static props.
            local same=self.rows and #self.rows==#self.order
            k.items={}
            for i,r in ipairs(self.order) do
                if r.sentBase~=r.base then r.sentBase,r.sentPose=r.base,point(r.base) end
                local row={i=r.id,alt=r.alt or nil,k=r.slot,f=r.sentPose,o=r.open or nil,x=r.broken or nil,c=packMask(r)}
                row.lid=r.lid or nil
                row.air=r.launched or r.flying or nil
                row.crack=r.cracked or nil
                if r.rounds then row.ammo=r.ammo end
                if r.slot=="battery" and r.dir then row.d=vector(r.dir) end
                if r.slot=="bike" then row.t=round(r.turn) end
                if r.slot=="auto" and not r.broken then row.d=vector(r.dir) end
                local prev=same and self.rows[i]
                local d,a=row.d,prev and prev.d
                if not prev or prev.i~=row.i or prev.k~=row.k or prev.alt~=row.alt or prev.f~=row.f
                    or prev.lid~=row.lid or prev.air~=row.air or prev.crack~=row.crack or prev.ammo~=row.ammo
                    or prev.o~=row.o or prev.x~=row.x or prev.c~=row.c or prev.t~=row.t
                    or (d~=a and (not d or not a or d[1]~=a[1] or d[2]~=a[2] or d[3]~=a[3])) then
                    same=false
                end
                k.items[i]=row
            end
            if not same then self.layout=(self.layout or 0)+1 end
            self.rows=k.items
        else self.rows=nil end
        for _,e in ipairs(self.hits) do
            if scene.now-e.t<.98 then
                k.shots=k.shots or {}
                k.shots[#k.shots+1]=e.s
            end
        end
        -- This bounded list survives both a lost launch and a burst of bullets.
        -- It never repeats visual or player damage events.
        for _,e in ipairs(self.impacts) do
            if scene.now-e.t<4.5 then
                k.impacts=k.impacts or {}
                k.impacts[#k.impacts+1]=e.s
            end
        end
        return k
    end
    function b:remove(p)
        stance(p,nil)
        for _,k in ipairs({"held","fallen"}) do drop(p,k) end
        for _,r in pairs(p.items or {}) do dispose(r) end
        p.items,p.bike,p.gun,p.serial,p.mountPose=nil,nil,nil,nil,nil
    end
    function b:peer(p,s,loading)
        local k=s.kit
        if not k then self:remove(p) p.moreItems=false return end
        p.items=p.items or {}
        if not k.partial then
            p.moreItems=false
            local list=k.items or {}
            local riding,mount=k.riding,k.mount
            if not k.items then
                -- Older peers have single equipment slots.
                if k.bike then riding=-1 list[#list+1]={i=-1,k="bike",f=k.bike} end
                if k.gun then mount=-2 list[#list+1]={i=-2,k="gun",f=k.gun} end
                for _,name in ipairs({"net","house"}) do
                    local item=k[name]
                    if item then list[#list+1]={i=item.i,k=name,f=item.f,cut=item.cut} end
                end
            end
            local seen={}
            for _,item in ipairs(list) do
                local i,kind=item.i,item.k
                seen[i]=true
                local r=p.items[i]
                if r and (r.slot~=kind or (r.alt or false)~=(item.alt or false) or (r.broken and not item.x)) then
                    dispose(r) p.items[i]=nil r=nil
                end
                if not r and not scene.buildCredit then
                    p.moreItems=true
                elseif not (loading and r) then
                    local frame=decodeFrame(item.f)
                    local fresh=not r
                    if fresh then
                        scene.buildCredit=false
                        r=create(kind,frame,i,item.alt,p.player,k.v~=73,(k.build or 0)<75) p.items[i]=r
                    end
                    if r.hatch then r.lid=item.lid end
                    if r.rounds then r.ammo=clamp(item.ammo or r.ammo,0,#r.rounds) end
                    if kind=="battery" and item.d then r.dir=pos(item.d).Unit end
                    if kind=="bird" then
                        r.flying=item.air
                        if item.crack and not r.cracked then
                            if not fresh then b:shatter(r.glass) end
                            r.cracked=true r.glass.Transparency=.88
                        end
                    elseif kind=="scout" then r.launched=item.air end
                    if (kind=="sack" or kind=="bird" or kind=="scout" or kind=="battery" or kind=="block" or kind=="slab" or kind=="crate" or kind=="scope" or kind=="lamp" or kind=="barricade" or kind=="tower" or kind=="gun" or kind=="auto" or kind=="deck") and not item.x then r.goal=frame end
                    if item.x then r.goal=nil end
                    if kind=="bike" and not r.broken then
                        local elapsed=scene.now-(r.sample or -1)
                        local delta=r.goal and frame.Position-r.goal.Position or ZERO
                        r.period=elapsed>.015 and elapsed<.55 and delta.Magnitude<elapsed*85 and elapsed or 0
                        r.velocity=r.period>0 and delta/elapsed or ZERO
                        r.sample=scene.now
                        r.goal,r.steer=frame,item.t or 0
                        if i~=riding and (not r.parked or fresh or item.x or (frame.Position-r.base.Position).Magnitude>.002) then bikePose(r,frame,r.steer) end
                        r.parked=i~=riding
                        if r.parked and r.engine then r.engine:Destroy() r.engine=nil end
                    elseif kind=="auto" and item.d then r.track=pos(item.d).Unit
                    elseif r.parts then
                        local cut=item.cut
                        if item.c and item.c~=r.received then
                            cut=unpackMask(item.c)
                            r.received=item.c
                        end
                        if cut and cut~="" and cut~=r.cut then breakSections(r,cut,scene,fresh) end
                        if r.open~=item.o then
                            r.open=item.o
                            if not fresh then audio:one("door",.42,1) end
                        end
                        if fresh then leaf(r) end
                    end
                    if item.x then ruin(r,not fresh and p.player or nil) end
                end
            end
            for i,r in pairs(p.items) do
                if not seen[i] then dispose(r) p.items[i]=nil end
            end
            if p.gun and p.gun~=p.items[mount] and p.gun.root.Parent and not p.gun.broken then
                p.gun.head:PivotTo(p.gun.base*CF(0,3,0))
                p.gun.seat:PivotTo(p.gun.base)
            end
            p.bike,p.gun=p.items[riding],p.items[mount]
        end
        if loading then return end
        if p.held and p.held.kind~=k.w then drop(p,"held") end
        if (k.w==1 or k.w==2) and not p.held then p.held=weapon(k.w) end
        if not p.serial or p.life~=k.life then
            p.serial,p.joinSeq,p.blasts=k.seq,k.seq,{}
            p.life=k.life
        end
        for n in pairs(p.blasts) do
            if n<k.seq-128 then p.blasts[n]=nil p.joinSeq=math.max(p.joinSeq,n) end
        end
        for _,impact in ipairs(k.impacts or {}) do structures(impact,p) end
        for _,shot in ipairs(k.shots or {}) do
            if shot.n>p.serial then
                p.serial=shot.n
                local z=pos(shot.z)
                local life=p.life
                local function contact()
                    if scene.peers[p.uid]~=p or p.life~=life then return end
                    apply(shot,p.uid)
                    if shot.k==2 and shot.s~="v" and shot.s~="p" then scene:blast(packHit(z,UP)) end
                end
                if shot.k==4 or shot.k==5 then contact()
                else
                    p.kick=1
                    trace(pos(shot.a),z,shot.k,contact,shot.arc,shot.k==1 and p.held or nil,shot.s and shot or nil)
                end
            end
        end
    end
    function b:draw(p,root,dt)
        local k=p.state.kit
        if not k then return end
        p.kick=damp(p.kick or 0,0,15,dt)
        local dir=k.aim and pos(k.aim).Unit or (root and root.CFrame.LookVector or V(0,0,-1))
        p.dir=dir
        if p.gun and not p.gun.broken and k.w==3 then gunPose(p.gun,dir,p.kick) end
        local mounted
        local aircraft=k.pilot and p.items and p.items[k.pilot]
        if aircraft and not aircraft.broken then mounted=aircraft.base*CF(birdSpec.seat*aircraft.scale)
        elseif p.bike and not p.bike.broken then
            local r=p.bike
            local alpha=1-math.exp(-dt*17)
            local target=r.goal+r.velocity*math.min(.14,r.period,scene.now-r.sample)
            bikePose(r,r.base:Lerp(target,alpha),damp(r.turn,r.steer,12,dt),true)
            if not r.engine and audio.volume>0 then
                local emitter=r.body:FindFirstChild("Tank")
                r.engine=make("Sound",emitter,{Name="Bike",SoundId="rbxassetid://"..sounds.bikeEngine[1],
                    Looped=true,RollOffMinDistance=7,RollOffMaxDistance=105,Volume=0})
                r.engine:Play()
            end
            if r.engine then
                local speed=clamp(r.velocity.Magnitude/61,0,1)
                r.engine.Volume=audio.volume*(.24+.18*speed)
                r.engine.PlaybackSpeed=damp(r.engine.PlaybackSpeed or 1,.72+speed,8,dt)
            end
            mounted=r.base*CF(0,3.39,.58)
        elseif p.gun and k.w==3 and p.gun.platform then mounted=p.gun.platform*CF(0,2.95,2.12) end
        p.mountPose=mounted
        -- Move only the rendered root joint. Never teleport a remote character.
        stance(p,root and p.player.Character,k.w,mounted,dt,k.reload,p.kick,root,mounted)
        for _,r in pairs(p.items or {}) do
            fieldPose(r,dt)
            if r.door then leaf(r,dt) end
            if r.radar and not r.broken and scene.now>=(r.nextDraw or 0) then
                r.nextDraw=scene.now+.06
                r.radar:PivotTo(r.base*CF(0,5.3,2.4)*A(0,scene.now*2.7,0))
                if r.track then gunPose(r,r.track,p.kick) end
            end
        end
        if p.held then
            p.held.root.Parent=root and workspace or nil
            if root then weaponPose(p.held,handPose(root,dir,k.w),k.reload or 0,p.kick) end
        end
    end
    local function fallen(p,root,dt)
        if not p.fallen then
            local model=unit("TCK_Fallen",workspace)
            piece(model,"Jacket",olive,CF(),V(1.79,1.93,.89))
            piece(model,"Carrier",khaki,CF(0,.14,-.47),V(1.51,1.507,.27))
            piece(model,"Helmet",dark,CF(0,1.49,0),V(1.32,1.08,1.14),smooth,Enum.PartType.Ball)
            for _,q in ipairs(sides) do
                piece(model,"Sleeve",olive,CF(1.34*q,-.15,0)*A(.21,0,q*.38),V(.712,1.87,.754))
                piece(model,"Leg",olive,CF(.56*q,-1.91,0)*A(.07,0,q*.15),V(.811,1.89,.829))
                piece(model,"Boot",black,CF(.69*q,-2.81,-.15),V(.84,.631,1.17))
            end
            local groundHit=workspace:Raycast(root.Position,-UP*8,b.ray)
            local target=groundHit and groundHit.Position or root.Position-UP*2.7
            p.fallen={root=model,t=0,start=root.CFrame,finish=CF(target+UP*.66)*root.CFrame.Rotation*A(pi/2,0,.26)}
        end
        local f=p.fallen
        f.t=math.min(1,f.t+dt*2.5)
        f.root:PivotTo(f.start:Lerp(f.finish,math.sin(f.t*pi*.5)))
    end
    function b:body(p,root,dt)
        if root and p.state.kit and p.state.kit.dead then fallen(p,root,dt)
        else drop(p,"fallen") end
    end
    function b:key(key)
        local K=Enum.KeyCode
        if self.control then
            if key==K.H then return false end
            if (remote.menu and remote.menu.Visible) or remote.inMenu or remote.unfocused then return false end
            return self:fieldKey(key)
        end
        if key==K.E and (self.station or self.ride) then
            if self.station then self:off() else self:dismount() end
            return true
        end
        if self.dead then return false end
        if self.build then
            if key==K.X then self:cancelBuild()
            elseif key==K.Q or key==K.R then
                local tick=input:IsKeyDown(K.LeftShift) and pi/180 or pi/12
                self.build.angle=(self.build.angle+(key==K.Q and 1 or -1)*tick+pi)%(2*pi)-pi
                self.angles[self.build.key]=self.build.angle
            elseif key==K.T then self.build.angle=0 self.angles[self.build.key]=0
            else return false end
            return true
        end
        if key==K.B or key==K.N then enterScout(key==K.B and 1 or 2) return true end
        if key==K.Delete then
            local h=pick()
            if h and h.owner==uid and self.items[h.gen]==h.item and h.item then self:erase(h.item)
            elseif h and h.owner==uid and h.slot=="pad" then remote:removePad(h.item.pad) scene.changed()
            elseif h and h.owner==uid and (h.slot=="v" or h.slot=="p") and h.item~=current() then
                local r=h.item
                for key,obj in pairs(slots) do
                    if obj==r and not (key==2 and scene.glide) then
                        slots[key]=nil
                        dispose(obj)
                        if key<=2 then
                            for n,other in pairs(slots) do
                                if other.kind==key then slots[key],slots[n]=other,nil break end
                            end
                        end
                        scene.changed()
                        break
                    end
                end
            elseif h and h.owner~=uid then info("Можно удалить только свой объект.","You can only remove your own props.") end
            return true
        end
        if key==K.E and self:interact() then return true end
        if key==K.One then self:equip(1)
        elseif key==K.Two then self:equip(2)
        elseif self.w==0 then return false
        elseif key==K.X then self:off()
        elseif key==K.R then reload()
        elseif key==K.C and self.w~=3 then
            self.zoom,self.aimKey,self.aimMode=false,nil,nil
            self.first=not self.first
            user.CameraMode=self.first and Enum.CameraMode.LockFirstPerson or Enum.CameraMode.Classic
        elseif key==K.Z then self.zoom=not self.zoom
        else return false end
        return true
    end
    -- A scan uses the last rendered flight and local terrain directly below it.
    -- Low flights and obstructed targets never produce an interception event.
    local function scan(r)
        local origin=r.base.Position+UP*3
        local nearest,point,object,owner=50/.28
        local function consider(d,key,at)
            if not d or not at or d.spent then return end
            local length=(at-origin).Magnitude
            if length>=nearest or length<.1 then return end
            if not airborne(at) then return end
            if workspace:Raycast(origin,at-origin,b.road) then return end
            point,object,owner,nearest=at,d,key,length
        end
        local f=remote.flight
        if f and not f.shot then consider(remote.rig,uid,f.pos) end
        for key,p in pairs(scene.peers) do
            local d=p.d
            if d and d.target and scene.now-p.at<1.4 then consider(d,key,d.frame.Position) end
        end
        r.target,r.owner,r.point=object,owner,point
        r.lamp.Color=point and amber or mint
    end
    function b:automate(dt)
        for _,r in ipairs(self.order) do
            if r.door then leaf(r,dt) end
            if r.radar and not r.broken then
                r.radar:PivotTo(r.base*CF(0,5.3,2.4)*A(0,scene.now*2.7,0))
                if scene.now>=(r.scan or 0) then
                    r.scan=scene.now+.1
                    scan(r)
                end
                local at=r.base.Position+UP*3
                local goal=r.point and (r.point-at).Unit or r.base.LookVector
                local nextDir=r.dir:Lerp(goal,1-math.exp(-dt*11))
                r.recoil=damp(r.recoil or 0,0,14,dt)
                gunPose(r,nextDir.Magnitude>.01 and nextDir.Unit or goal,r.recoil)
                if r.target and r.dir:Dot(goal)>.992 and scene.now>=(r.fireAt or 0)
                    and scene.now>=(self.autoNext or 0) then
                    scan(r)
                    if r.point and r.dir:Dot((r.point-at).Unit)>.992 then
                        r.side=not r.side
                        local a=r.firePose*V(r.side and -.539 or .539,.138,-4.77)
                        local z=r.point
                        if not workspace:Raycast(a,z-a,self.road) then
                            local spread=.007+.012*clamp((z-a).Magnitude/178,0,1)
                            local aim=(z-a).Unit
                            local jitter=V(math.random()-.5,math.random()-.5,math.random()-.5)*spread*2
                            local endAt=a+(aim+jitter).Unit*(z-a).Magnitude
                            local radius=r.target.kind==4 and .71 or 1.42
                            local on=(endAt-z).Magnitude<=radius and math.random()>.13
                            local shot=record(3,a,endAt,on and {slot="d",owner=r.owner,gen=r.target.id})
                            z=endAt
                            trace(a,z,3,function() apply(shot,uid) end,nil,nil,shot)
                            r.recoil,r.fireAt,self.autoNext=1,scene.now+.19,scene.now+.082
                        end
                    end
                end
            end
        end
    end
    local function hudButton(h,key,text,x,y,w,fn)
        local o=make("TextButton",h,{Name=key,Text=text,TextColor3=ink,Font=Enum.Font.GothamBold,
            TextSize=13,BackgroundColor3=navy,BorderSizePixel=0,Size=UDim2.fromOffset(w,39),
            Position=UDim2.new(1,x,1,y),BackgroundTransparency=.09})
        make("UICorner",o,{CornerRadius=UDim.new(0,9)})
        if fn then api:Connect(o.Activated,fn) end
        return o
    end
    function b:bind(gui)
        self.pings={}
        local panel=api:CreateLabel("",{Id="kit_panel"})
        panel.Size=UDim2.new(1,0,0,705)
        local buttons={
            {"ak",tr("АК   /   30 · 2×","AK   /   30 · 2×"),function() self:equip(1) end},
            {"rpg",tr("Выдать РПГ","Equip RPG"),function() self:equip(2) end},
            {"gun",tr("Зенитка","AA turret"),function() self:place("gun") end},
            {"bike",tr("Питбайк","Pit bike"),function() self:place("bike") end},
            {"house",tr("Дом · 2 этажа","2-storey house"),function() self:place("house") end},
            {"net",tr("Сетка · 5×5 м","Net · 5×5 m"),function() self:place("net") end},
            {"auto",tr("Автозенитка","Radar AA"),function() self:place("auto") end},
            {"crate",tr("Ящик припасов","Supplies"),function() self:place("crate") end},
            {"canopy",tr("Сетка · навес","Overhead net"),function() self:place("canopy") end},
            {"cottage",tr("Дом · 1 этаж","Cottage"),function() self:place("cottage") end},
            {"sack",tr("Мешки · 1 м","Sandbags"),function() self:place("sack") end},
            {"block",tr("Блок дома","Wall block"),function() self:place("block") end},
            {"battery",tr("Катюша","Katyusha"),function() self:place("battery") end},
            {"scope",tr("Радар","Radar"),function() self:place("scope") end},
            {"scout",tr("Разведчик","Scout"),function() self:place("scout") end},
            {"drone1",tr("Камера 1  /  B","Scout 1  /  B"),function() enterScout(1) end},
            {"deck",tr("Площадка","Helipad"),function() self:place("deck") end},
            {"drone2",tr("Камера 2  /  N","Scout 2  /  N"),function() enterScout(2) end},
            {"bird","Little Bird",function() self:place("bird") end},
            {"skip",tr("Без КД  ·  выкл","No CD  ·  off"),function()
                self.skip=not self.skip scene.dirty=true
                self.vote.Text=self.skip and tr("Без КД  ·  вкл","No CD  ·  on") or tr("Без КД  ·  выкл","No CD  ·  off")
            end},
            {"lamp",tr("Прожектор","Floodlight"),function() self:place("lamp") end},
            {"tower",tr("Вышка","Tower"),function() self:place("tower") end},
            {"flats",tr("Дом · 5 этажей","5-storey flats"),function() self:place("flats") end},
            {"slab",tr("Перекрытие","Floor slab"),function() self:place("slab") end},
            {"barricade",tr("Отбойник","Barrier"),function() self:place("barricade") end},
            {"flags",tr("Символика","Markings"),function()
                toggleMarks()
                saveSettings()
                self.flags.Text=plain and tr("Без символики","Plain") or tr("С символикой","Marked")
            end},
            {"use",tr("Сесть / выйти · E","Use / exit · E"),function() self:key(Enum.KeyCode.E) end},
            {"off",tr("Убрать оружие","Holster"),function() self:off() end},
            {"remove",tr("Убрать объекты","Remove props"),function()
                self:clearItems()
            end}
        }
        local heading=make("TextLabel",panel,{Text=tr("7.6    /    СНАРЯЖЕНИЕ И ОБЪЕКТЫ","7.6    /    EQUIPMENT AND PROPS"),Font=Enum.Font.GothamBold,
            TextColor3=mint,BackgroundTransparency=1,TextSize=12,Size=UDim2.new(1,0,0,24)})
        self.counters={}
        for i,v in ipairs(buttons) do
            local x=(i-1)%2
            local o=hudButton(panel,v[1],v[2],0,0,100,v[3])
            o.Position=UDim2.new(x*.5,x*4,0,28+math.floor((i-1)/2)*42)
            o.Size=UDim2.new(.5,-4,0,36)
            if v[1]=="flags" then
                self.flags=o
                o.Text=plain and tr("Без символики","Plain") or tr("С символикой","Marked")
            elseif v[1]=="skip" then self.vote=o o.TextSize=12
            elseif field[v[1]] or v[1]=="bike" then
                self.counters[v[1]]={title=v[2],button=o}
                o.TextSize=12
                countLabel(v[1])
            end
            o.BackgroundColor3=i<=2 and rgb(42,82,72) or i>27 and rgb(66,51,55) or rgb(39,53,68)
        end
        local tips=input.KeyboardEnabled and tr(
            "1 / 2   АК / РПГ      ЛКМ   огонь      ПКМ   2×\nC   вид      R   магазин      X   убрать\nCtrl + W   свеча    E   сесть / дверь    Del   удалить",
            "1 / 2   AK / RPG      LMB   fire      RMB   2×\nC   view      R   reload      X   holster\nCtrl + W   wheelie      E   use      Del   remove")
            or tr("Закрой меню и наведи камеру.\nУдерживай «Огонь» для очереди.\nНа ходу удерживай «Свеча».",
            "Close the menu and aim the camera.\nHold Fire for a burst.\nHold Wheelie while moving.")
        make("TextLabel",panel,{Text=tips,TextColor3=ink,Font=Enum.Font.GothamMedium,TextSize=12,
            BackgroundTransparency=1,Position=UDim2.fromOffset(0,656),Size=UDim2.new(1,0,0,49)})
        if not gui then return end
        local h=make("Frame",gui,{Name="TCK_Kit",BackgroundTransparency=1,Size=UDim2.fromScale(1,1)})
        self.overlay=h
        local function plate(parent,name,x,y,w,height)
            local p=make("Frame",parent,{Name=name,Size=UDim2.fromOffset(w,height),Position=UDim2.fromScale(x,y),
                BackgroundColor3=rgb(9,24,28),BackgroundTransparency=.16,AnchorPoint=Vector2.new(.5,.5),BorderSizePixel=0,ZIndex=8})
            make("UICorner",p,{CornerRadius=UDim.new(0,7)})
            make("UIStroke",p,{Color=rgb(84,150,143),Thickness=1,Transparency=.32})
            return p
        end
        local function textAt(parent,text,size)
            return make("TextLabel",parent,{Size=UDim2.fromScale(1,1),Text=text,TextColor3=mint,Font=Enum.Font.Code,
                TextSize=size,BackgroundTransparency=1,TextStrokeTransparency=.65,ZIndex=11})
        end
        local panel=make("Frame",h,{Name="Flight",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Visible=false})
        self.console=panel
        self.header=textAt(plate(panel,"Mode",.5,.105,334,32),"",17)
        self.telemetry=textAt(plate(panel,"Position",.5,.165,334,28),"",15)
        self.hint=textAt(plate(panel,"Controls",.5,.92,526,38),"",14)
        self.reticle=textAt(plate(panel,"Crosshair",.5,.5,70,42),"─  +  ─",18)
        self.reticle.Parent.BackgroundTransparency=1
        self.rackPanel=make("Frame",panel,{Name="Fire control",Size=UDim2.fromScale(1,1),BackgroundTransparency=1})
        local rp=self.rackPanel
        for i=1,9 do
            for _,horizontal in ipairs({true,false}) do
                local grid=make("Frame",rp,{Name="Grid",BorderSizePixel=0,BackgroundColor3=mint,BackgroundTransparency=.87,
                    Position=UDim2.fromScale(horizontal and 0 or i*.1,horizontal and i*.1 or 0),
                    Size=horizontal and UDim2.new(1,0,0,1) or UDim2.new(0,1,1,0)})
            end
        end
        textAt(plate(rp,"Compass",.12,.105,93,26),"↑  N",16)
        local rack=plate(rp,"Magazine",.5,.853,302,26)
        self.cells={}
        for i=1,16 do
            self.cells[i]=make("Frame",rack,{Size=UDim2.fromOffset(13,14),Position=UDim2.fromOffset(9+(i-1)*18,6),
                BackgroundColor3=mint,BorderSizePixel=0,ZIndex=10})
        end
        self.pin=plate(rp,"Target",.5,.5,45,45)
        self.pin.BackgroundTransparency=.63
        textAt(self.pin,"⊕",32).TextColor3=amber
        local radar=plate(h,"PPI",.13,.72,182,182)
        self.radarUI=radar radar.Visible=false
        radar:FindFirstChildOfClass("UICorner").CornerRadius=UDim.new(1,0)
        for i=1,3 do
            local ring=plate(radar,"Range",.5,.5,55*i,55*i)
            ring.BackgroundTransparency=1
            ring:FindFirstChildOfClass("UICorner").CornerRadius=UDim.new(1,0)
        end
        for i=0,35 do
            local a=pi*i/18
            make("Frame",radar,{Size=UDim2.fromOffset(1,i%3==0 and 8 or 4),BorderSizePixel=0,BackgroundColor3=mint,
                Rotation=i*10,ZIndex=9,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5+.47*math.sin(a),.5-.47*math.cos(a))})
        end
        local north=textAt(radar,"N",13)
        north.Size=UDim2.fromOffset(18,18) north.Position=UDim2.fromOffset(82,9)
        self.sweep=make("Frame",radar,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),
            Size=UDim2.fromScale(1,1),BackgroundTransparency=1,ZIndex=10})
        for i=0,15 do
            local a=-i*.029
            make("Frame",self.sweep,{Size=UDim2.fromOffset(2,81),Position=UDim2.fromScale(.5+.222*math.sin(a),.5-.222*math.cos(a)),
                AnchorPoint=Vector2.new(.5,.5),Rotation=math.deg(a),BorderSizePixel=0,BackgroundColor3=mint,
                BackgroundTransparency=i==0 and .12 or .66+i*.021,ZIndex=10})
        end

        local function label(name,y,w,t)
            return make("TextLabel",h,{Name=name,Text="",TextColor3=ink,Font=Enum.Font.Code,TextSize=t,
                AnchorPoint=Vector2.new(.5,.5),Position=UDim2.new(.5,0,.5,y),Size=UDim2.fromOffset(w,t+13),
                TextStrokeTransparency=.28,BackgroundTransparency=1,Visible=false})
        end
        -- A separate camera keeps the hands visible at walls and through the
        -- host camera transparency controller. Ballistics still use world space.
        self.viewport=make("ViewportFrame",h,{Name="Hands",Size=UDim2.fromScale(1,1),
            BackgroundTransparency=1,Visible=false,Ambient=rgb(162,164,174),
            LightColor=rgb(255,239,210),LightDirection=V(-.5,-1,-.38)})
        self.eye=make("Camera",self.viewport,{FieldOfView=65})
        self.viewport.CurrentCamera=self.eye
        -- True viewport centre. Use geometry instead of a font glyph with a baseline.
        self.cross=make("Frame",h,{Name="Aim",Size=UDim2.fromOffset(2,2),AnchorPoint=Vector2.new(.5,.5),
            Position=UDim2.fromScale(.5,.5),BorderSizePixel=0,BackgroundColor3=ink,Visible=false,ZIndex=5})
        make("UIStroke",self.cross,{Color=black,Thickness=1,Transparency=.18})
        self.ticks={}
        for i=1,4 do
            local tick=make("Frame",self.cross,{Name="Tick",AnchorPoint=Vector2.new(.5,.5),BorderSizePixel=0,
                BackgroundColor3=ink,Size=UDim2.fromOffset(i<=2 and 8 or 2,i<=2 and 2 or 8),ZIndex=5})
            make("UIStroke",tick,{Color=black,Thickness=1,Transparency=.24})
            self.ticks[i]=tick
        end
        self.notice=label("SupplyAlert",0,354,16)
        self.notice.AnchorPoint=Vector2.new(.5,0)
        self.notice.Position=UDim2.new(.5,0,0,62)
        self.notice.BackgroundColor3=navy
        self.notice.BackgroundTransparency=.12
        self.notice.TextColor3=amber
        make("UICorner",self.notice,{CornerRadius=UDim.new(0,8)})
        self.banner=label("Status",48,350,18)
        self.readout=label("Loadout",0,305,15)
        self.readout.AnchorPoint=Vector2.new(1,1)
        self.readout.Position=UDim2.new(1,-18,1,input.TouchEnabled and not input.KeyboardEnabled and -334 or -98)
        self.readout.ZIndex=7
        self.readout.BackgroundColor3=navy
        self.readout.BackgroundTransparency=.16
        make("UICorner",self.readout,{CornerRadius=UDim.new(0,8)})
        local scope=make("Frame",h,{Name="Optic",Size=UDim2.fromOffset(390,390),AnchorPoint=Vector2.new(.5,.5),
            Position=UDim2.fromScale(.5,.5),BackgroundTransparency=.94,BackgroundColor3=rgb(33,65,68),ZIndex=2,Visible=false})
        self.scope=scope
        make("UICorner",scope,{CornerRadius=UDim.new(1,0)})
        make("UIStroke",scope,{Color=black,Thickness=4,Transparency=.12})
        -- Inner lens coating and the rubber rim follow the projected
        -- aperture at every aspect ratio, including portrait touchscreens.
        self.rings={}
        for _,style in ipairs({{.979,.008,rgb(121,155,153),.58},{1.015,.026,black,.13},
            {1.19,.014,rgb(80,87,86),.25},{1.236,.038,black,.21},{1.33,.059,black,.63}}) do
            local ring=make("Frame",scope,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),
                Size=UDim2.fromScale(style[1],style[1]),BackgroundTransparency=1,ZIndex=2})
            make("UICorner",ring,{CornerRadius=UDim.new(1,0)})
            local stroke=make("UIStroke",ring,{Color=style[3],Transparency=style[4]})
            self.rings[#self.rings+1]={stroke,style[2]}
        end
        local function mark(x,y,w,d,color)
            return make("Frame",scope,{BorderSizePixel=0,BackgroundColor3=color or black,AnchorPoint=Vector2.new(.5,.5),
                Position=UDim2.fromScale(.5+x,.5+y),Size=UDim2.fromScale(w,d),ZIndex=3})
        end
        for _,q in ipairs(sides) do
            mark(q*.27,0,.46,.004)
            mark(0,q*.27,.004,.46)
            mark(q*.37,0,.26,.013)
            mark(0,q*.37,.013,.26)
            for i=1,5 do
                local len=i%2==0 and .048 or .025
                mark(q*i*.042,0,.004,len)
                mark(0,q*i*.042,len,.004)
            end
        end
        for _,q in ipairs(sides) do
            mark(q*.012,.013,.032,.005,rgb(236,64,33)).Rotation=q*45
        end
        self.confirmHit=make("Frame",h,{Name="Hit confirmation",BackgroundTransparency=1,AnchorPoint=Vector2.new(.5,.5),
            Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(36,36),ZIndex=15,Visible=false})
        for _,q in ipairs(sides) do for _,j in ipairs(sides) do
            make("Frame",self.confirmHit,{AnchorPoint=Vector2.new(.5,.5),Size=UDim2.fromOffset(7,2),BorderSizePixel=0,
                BackgroundColor3=ink,Position=UDim2.fromScale(.5+q*.27,.5+j*.27),Rotation=q*j*45,ZIndex=16})
        end end
        self.impactDot=make("Frame",h,{Name="Point of impact",BackgroundTransparency=1,AnchorPoint=Vector2.new(.5,.5),
            Size=UDim2.fromOffset(8,8),Visible=false,ZIndex=13})
        make("UICorner",self.impactDot,{CornerRadius=UDim.new(1,0)})
        self.impactRing=make("UIStroke",self.impactDot,{Thickness=1.5,Color=ink})
        self.context=hudButton(h,"InteractItem","",0,0,224,function() self:key(Enum.KeyCode.E) end)
        self.context.AnchorPoint=Vector2.new(.5,1)
        self.context.Position=UDim2.new(.5,0,1,-73)
        self.context.Visible=false
        self.buildUI=make("Frame",h,{Name="Build",Size=UDim2.fromOffset(318,78),AnchorPoint=Vector2.new(.5,1),
            Position=UDim2.new(.5,0,1,-36),BackgroundColor3=navy,BackgroundTransparency=.08,Visible=false})
        make("UICorner",self.buildUI,{CornerRadius=UDim.new(0,10)})
        self.angleLabel=make("TextLabel",self.buildUI,{Text=tr("ЛКМ  ·  поставить    Q / R  ·  поворот","LMB  ·  place    Q / R  ·  rotate"),
            Size=UDim2.new(1,0,0,28),TextColor3=mint,Font=Enum.Font.GothamBold,TextSize=13,BackgroundTransparency=1})
        for i,key in ipairs({"Q","R","Place","X"}) do
            local caption=({ "↺  Q","R  ↻",tr("Ставить","Place"),tr("Выход X","Exit X")})[i]
            local btn=hudButton(self.buildUI,key,caption,-318+(i-1)*77+6,-46,74,function()
                if key=="Place" then self:confirm() else self:key(Enum.KeyCode[key]) end
            end)
            btn.BackgroundColor3=i==3 and rgb(42,82,72) or i==4 and rgb(90,51,54) or rgb(39,53,68)
        end
        self.touch={}
        local function touch(key,text,x,y,fn)
            local o=hudButton(h,key,text,x,y,74,fn)
            self.touch[key]=o
            o.Visible=false
            return o
        end
        local shot=touch("shot",tr("Огонь","Fire"),-96,-142)
        shot.BackgroundColor3=rgb(155,74,44)
        touch("scope","2×",-96,-190,function() self:key(Enum.KeyCode.Z) end)
        touch("view","C",-180,-190,function() self:key(Enum.KeyCode.C) end)
        touch("reload","R",-180,-142,reload)
        touch("exit","X",-96,-238,function() self:off() end)
        touch("hop","E",-182,-238,function() self:dismount() end)
        local slide=touch("slide",tr("Занос","Drift"),-96,-288)
        local stunt=touch("stunt",tr("Свеча","Wheelie"),-180,-288)
        local function hold(o,fn)
            api:Connect(o.InputBegan,function(k)
                if k.UserInputType==Enum.UserInputType.Touch then o.TextColor3=mint fn(k) end
            end)
        end
        hold(shot,function(k) self.fire=k end)
        hold(slide,function(k) scene.slide=k end)
        hold(stunt,function(k) self.stunt=k end)
        if input.InputChanged then
            api:Connect(input.InputChanged,function(k,processed)
                if not processed and k.UserInputType==Enum.UserInputType.MouseWheel and self.control
                    and self.control.slot=="battery" and not self.driving and not remote.inMenu and not remote.unfocused then
                    self.mapGoal=clamp(self.mapGoal*1.19^(-k.Position.Z),75,1200)
                end
            end)
        end
        api:Connect(input.InputBegan,function(k,processed)
            if processed or input:GetFocusedTextBox() then return end
            if self.control and k.UserInputType==Enum.UserInputType.MouseButton1 then
                if self.control.slot=="bird" then self.trigger=k end
                trigger() return
            end
            if self.build and k.UserInputType==Enum.UserInputType.MouseButton1 then self:confirm() return end
            if self.w==0 then return end
            if k.UserInputType==Enum.UserInputType.MouseButton1 then self.fire=k
            elseif k.UserInputType==Enum.UserInputType.MouseButton2 then self.aimKey=k end
        end)
        api:Connect(input.InputEnded,function(k)
            if self.trigger==k then self.trigger=nil end
            if self.fire==k then self.fire=false shot.TextColor3=ink end
            if self.aimKey==k then self.aimKey=nil end
            if scene.slide==k then scene.slide=false slide.TextColor3=ink end
            if self.stunt==k then self.stunt=false stunt.TextColor3=ink end
        end)
    end
    local function hud(aiming,progress)
        if not b.cross then return end
        local w=b.w
        b.cross.Visible=w>0
        local hit=b.hitAt and scene.now-b.hitAt<.17
        b.confirmHit.Visible=w>0 and hit or false
        b.impactDot.Visible=false
        if w>0 and b.impactAt and scene.now-b.impactAt<.28 and b.camera and b.camera.WorldToViewportPoint then
            local at,on=b.camera:WorldToViewportPoint(b.impactPoint)
            local age=(scene.now-b.impactAt)/.28
            b.impactDot.Visible=on
            b.impactDot.Position=UDim2.fromOffset(at.X,at.Y)
            b.impactDot.Size=UDim2.fromOffset(6+age*16,6+age*16)
            b.impactRing.Transparency=age
        end
        b.cross.BackgroundColor3=hit and amber or aiming and rgb(255,66,34) or ink
        b.cross.Size=UDim2.fromOffset(aiming and 4 or 2,aiming and 4 or 2)
        for i,tick in ipairs(b.ticks) do
            local delta=(i%2==0 and 1 or -1)*(10+b.kick*6)
            tick.Visible=not aiming
            tick.BackgroundColor3=hit and amber or ink
            tick.Position=UDim2.new(.5,i<=2 and delta or 0,.5,i>2 and delta or 0)
        end
        b.scope.Visible=aiming and w==1 and b.ads==1 or false
        if b.scope.Visible then
            b.scope.Size=UDim2.fromOffset(b.lensSize,b.lensSize)
            for _,ring in ipairs(b.rings) do ring[1].Thickness=math.max(1,b.lensSize*ring[2]) end
        end
        if scene.now>=(b.promptAt or 0) then
            b.nearby,b.nearOwner,b.nearAction=b:nearItem()
            b.promptAt=scene.now+.1
        end
        local nearby=not b.station and not b.ride and not b.control and b.nearby
        b.context.Visible=nearby~=nil and nearby~=false
        if nearby then
            local prompts={hatch=nearby.lid and tr("Закрыть люк","Close hatch") or tr("Открыть люк","Open hatch"),
                deck=tr("Пополнить вертолёт","Restock helicopter"),crate=tr("Пополниться","Resupply"),
                scope=b.link==nearby and tr("Отключить радар","Disconnect") or tr("Включить радар","Connect radar"),
                scout=tr("Разведчик","Scout"),battery=tr("Катюша","Katyusha"),bird="Little Bird"}
            b.context.Text="[ E ]   "..(prompts[b.nearAction] or nearby.door and (nearby.open and tr("Закрыть дверь","Close door") or tr("Открыть дверь","Open door"))
                or nearby.slot=="bike" and tr("Сесть на питбайк","Ride bike") or tr("За зенитку","Man turret"))
        end
        if b.noticeUntil and scene.now>b.noticeUntil then b.notice.Visible=false end
        b.banner.Visible=b.dead~=nil
        if b.dead then
            b.banner.Text=tr("ВЫ ПОГИБЛИ  ·  ","ELIMINATED  ·  ")..math.max(0,math.ceil(b.dead-scene.now))
            b.banner.TextColor3=amber
        end
        b.readout.Visible=w>0 or b.ride~=nil
        local ammo=w==1 and string.format("AK   %02d / 30   ∞",b.ammo)
            or w==2 and string.format("RPG   %d / 5",b.rockets) or w==3 and string.format("AA   %02d / 60   ∞",b.stationItem.ammo) or ""
        if b.reload then ammo=tr("ПЕРЕЗАРЯДКА  ","RELOAD  ")..math.floor(progress*100).."%"
        end
        local warning=b.ride and (b.ride.balance or 0)>1.8
        b.readout.TextColor3=warning and amber or ink
        b.readout.Text=(warning and tr("ОТПУСТИ CTRL    ","RELEASE CTRL    ") or b.ride and string.format("BIKE   %02d km/h    ",math.floor(abs(b.ride.velocity)*1.008)) or "")..ammo..(aiming and "   2×" or "")
        local rig=current()
        for key,o in pairs(b.touch) do
            local visible=w>0
            if key=="hop" or key=="stunt" then visible=b.ride~=nil
            elseif key=="slide" then visible=rig and rig.kind==1
            elseif key=="scope" then visible=w==1 or w==3
            elseif key=="view" then visible=w==1 or w==2 end
            o.Visible=input.TouchEnabled and visible==true
        end
    end
    function b:step(dt)
        local root=rootOf(user)
        if user.Character then self.ray.FilterDescendantsInstances={user.Character} end
        effects(math.min(.08,dt))
        if self.dead and scene.now>=self.dead then
            self.dead=nil
            show()
            drop(self,"fallen")
            self.life=id()
            self.hits,self.impacts={},{}
        end
        if self.dead and root then
            hide(user.Character)
            fallen(self,root,dt)
        end
        if self.build then
            if not root or current() or remote.flight or remote.open then self:cancelBuild()
            else self:previewNet() end
        end
        self:fieldStep(dt)
        self:automate(dt)
        if self.ride then ride(dt,self.ride) end
        if self.w>0 and (away(root) or current() or remote.flight or workspace.CurrentCamera~=self.camera) then self:off() end
        local progress=self.reload and (scene.now-self.reload)/self.duration or 0
        if progress>=1 then
            if self.w==1 then self.ammo=30 elseif self.w==3 then self.stationItem.ammo=60 end
            self.reload=nil
            progress=0
        end
        stance(self,user.Character,self.w,self.ride and self.ride.frame or self.station and self.station.frame,dt,progress,self.kick)
        if self.w==0 then hud(false,0) return end
        local locked=remote.inMenu or remote.unfocused or input:GetFocusedTextBox() or (remote.menu and remote.menu.Visible)
        if locked then self.fire=false self.aimKey=nil end
        local camera=self.camera
        if input.MouseEnabled then
            input.MouseBehavior=locked and Enum.MouseBehavior.Default or Enum.MouseBehavior.LockCenter
            input.MouseIconEnabled=locked and true or false
        end
        local zoom=(self.zoom or self.aimKey) and self.w~=2 and not self.reload and not locked
        -- Aiming from the shoulder temporarily borrows first person. Restore
        -- the previous mode on release, reload or opening the menu.
        if self.w==1 and zoom and not self.first and not self.aimMode then
            self.aimMode=user.CameraMode or Enum.CameraMode.Classic
            user.CameraMode=Enum.CameraMode.LockFirstPerson
        elseif self.aimMode and not zoom then
            user.CameraMode=self.aimMode
            self.aimMode=nil
        end
        local head=user.Character and user.Character:FindFirstChild("Head")
        -- Focus follows camera zoom even with the shoulder offset applied.
        local limit=self.close and 1.26 or .94
        local close=self.first or user.CameraMode==Enum.CameraMode.LockFirstPerson
            or (camera.Focus and (camera.Focus.Position-camera.CFrame.Position).Magnitude<limit)
            or (camera.CFrame.Position-root.Position).Magnitude<2.2
            or (head and (camera.CFrame.Position-head.Position).Magnitude<limit) or false
        self.close=close
        if self.w==1 and not locked and (self.punch or 0)>.0001 then
            local recoil=1-math.exp(-dt*27)
            camera.CFrame=camera.CFrame*A(self.punch*recoil,self.drift*recoil,0)
            self.punch=self.punch*(1-recoil)
            self.drift=self.drift*(1-recoil)
        end
        local aiming=zoom and (close or self.w==3) or false
        local factor=aiming and 2 or (self.fire and self.w==1 and not close and not locked) and 1.07 or 1
        local target=math.deg(2*math.atan(math.tan(math.rad(self.fov)*.5)/factor))
        camera.FieldOfView=damp(camera.FieldOfView,target,20,dt)
        self.kick=damp(self.kick,0,17,dt)
        self.dir=camera.CFrame.LookVector
        if not locked and not self.station and not self.ride and not root.Anchored then
            local flat=V(self.dir.X,0,self.dir.Z)
            if flat.Magnitude>.01 then root.CFrame=CFrame.lookAt(root.Position,root.Position+flat) end
        end
        if self.viewport and self.held then
            self.viewport.Visible=close
            if close then self.eye.CFrame=camera.CFrame self.eye.FieldOfView=camera.FieldOfView end
            local parent=close and self.viewport or workspace
            if self.held.root.Parent~=parent then self.held.root.Parent=parent end
        end
        if self.camHum and self.camHum.Parent then
            local offset=self.oldOffset+((close or locked) and ZERO or V(1.86,.34,0))
            self.offset=self.station and ZERO or close and self.oldOffset or self.offset:Lerp(offset,1-math.exp(-dt*20))
            self.camHum.CameraOffset=self.offset
        end
        if self.w==3 then
            local g=self.stationItem
            gunPose(g,self.dir,self.kick)
            root.CFrame=g.platform*CF(0,2.95,2.12)
            self.station.hum.Sit=true
            self.station.hum.Jump=false
            self.station.flat=g.platform
        else
            local at=handPose(root,self.dir,self.w)
            if self.w==2 then self.held.empty=self.rockets<1 end
            if close then
                local gait=not self.ride and self.camHum and self.camHum.MoveDirection.Magnitude or 0
                local sway=.009*math.sin(scene.now*4)+.022*gait*math.sin(scene.now*12)
                local move=input:GetMouseDelta()
                self.swayX=damp(self.swayX or 0,clamp(-move.X*.0015,-.05,.05),12,dt)
                self.swayY=damp(self.swayY or 0,clamp(move.Y*.0015,-.04,.04),12,dt)
                self.ads=damp(self.ads or 0,aiming and 1 or 0,21,dt)
                local draw=math.max(0,1-(scene.now-self.drawAt)/.32)^2
                local stride=gait*math.sin(scene.now*6)
                local hip=CF(.42+self.swayX+stride*.029,-.42+sway+self.swayY-draw*.48,-1.57+draw*.25)
                    *A(.025-.51*draw,.105+.11*draw,-.042+stride*.02-.39*draw)
                if self.held.eye then
                    if aiming and self.ads>.97 then self.ads=1 end
                    local tangent=math.tan(math.rad(camera.FieldOfView)*.5)
                    local view=camera.ViewportSize
                    local height=math.max(1,view.Y)
                    local radius=self.held.aperture
                    local relief=math.max(.55,radius*height/(math.max(1,math.min(view.X,height))*.64*tangent))
                    self.lensSize=height*radius/(tangent*relief)
                    local sight=CF(0,0,-relief)*self.held.eye:Inverse()
                    at=camera.CFrame*hip:Lerp(sight,self.ads)
                else at=camera.CFrame*hip end
            else
                self.ads=0
            end
            weaponPose(self.held,at,progress,self.kick,close,self.ads)
        end
        if not locked and self.fire then shoot(camera,root) end
        hud(aiming,progress)
    end
    -- Roblox writes animation transforms after RenderStepped. Clear walking
    -- tracks on seated limbs immediately before the engine applies the pose.
    local run=game:GetService("RunService")
    if run.PreSimulation then
        api:Connect(run.PreSimulation,function()
            local function hold(p)
                for joint in pairs(p.joints or {}) do
                    local name=joint.Name
                    if joint.Parent and (p.ride or p.station or p.bike or p.gun or
                        name:find("Shoulder") or name:find("Elbow")) then joint.Transform=CFrame.identity end
                end
            end
            hold(b)
            for _,p in pairs(scene.peers) do hold(p) end
        end)
    end
    return b
end

local function init(api)
    local user=game:GetService("Players").LocalPlayer
    local run=game:GetService("RunService")
    local input=game:GetService("UserInputService")
    local en=api:GetLanguage()=="en"
    local function tr(ru,eng) return en and eng or ru end
    local saved=api:LoadData("garage")
    if type(saved)~="table" then saved={} end
    plain=saved.neutral==true
    local selected=(saved.vehicle==2 or saved.vehicle==3 or saved.vehicle==4) and saved.vehicle or 1
    local sizes={1,.85,.7,1.15}
    local size=sizes[saved.garageSize] and saved.garageSize or 1
    local striped=saved.striped==true
    local headlights=saved.lights~=false
    local levels={0,.25,.5,.75,1}
    local gains={.55,.78,1,1.35,1.75}
    local sensitivity=gains[saved.mouseGain] and saved.mouseGain or 3
    local volume=levels[saved.soundLevel] and saved.soundLevel or 4
    local audio=garageAudio(api,levels[volume])
    local hornButton,refillButton
    local function save()
        api:SaveData("garage",{neutral=plain,striped=striped,lights=headlights,garageSize=size,vehicle=selected,soundLevel=volume,mouseGain=sensitivity})
    end
    local function scale(kind)
        return sizes[size]*(kind==1 and (.395/.28) or 1)
    end
    local mask,release=visibility()
    local follow,undress=costume()
    local uniform=false
    local remote,skinButton,removePad,guide,viewLabel,remotePrompt
    local slots={}
    local active,motion,display,battle
    local status,action,lightButton,selector,sizeMenu,recall
    local viewport,cam,badge,gui,prompt,instruments,climb,descend
    local closed=false
    local ray=RaycastParams.new()
    ray.FilterType=Enum.RaycastFilterType.Exclude
    ray.RespectCanCollide=true
    ray.IgnoreWater=true
    local overlap=OverlapParams.new()
    overlap.FilterType=Enum.RaycastFilterType.Exclude
    overlap.RespectCanCollide=true
    overlap.MaxParts=1
    local names={tr("Бусик","Van"),tr("Потужнолёт","Barrel plane"),tr("Герань","Geran"),tr("FPV-дрон","FPV quad")}
    local scene=sceneState(audio,ray,slots)
    local function filters(char)
        -- Декорации отключены от запросов. Исключаем также самого игрока.
        if char then
            ray.FilterDescendantsInstances={char}
            overlap.FilterDescendantsInstances={char}
        end
    end
    local function avatar()
        local char=user.Character
        local hum=char and char:FindFirstChildOfClass("Humanoid")
        local root=hum and (char:FindFirstChild("HumanoidRootPart") or hum.RootPart)
        if not root or not root.Parent or not char.Parent or hum.Health<=0 or hum.Sit
            or hum.SeatPart or root.Anchored then return end
        return char,hum,root
    end
    local function buttons()
        if not action then return end
        if hornButton then hornButton.Visible=active~=nil and active.kind==1 and volume>1 end
        local drone=selected>=3
        local deployed=remote and remote.rig and remote.rig.kind==selected or false
        local flying=remote and remote.flight~=nil
        if refillButton then refillButton.Visible=deployed and not flying and remote.rig.spent==true end
        if skinButton then
            skinButton.Text=uniform and tr("Форма   /   вернуть свой скин","uniform   /   restore avatar")
                or tr("Надеть форму","Wear uniform")
            skinButton.TextColor3=uniform and mint or ink
        end
        if removePad then removePad.Visible=drone and deployed and not flying end
        if guide then
            if selected==1 then
                guide.Text=input.KeyboardEnabled and tr(
                    "W / S   вперёд и назад    A / D   руль\nE   сесть / выйти    G   сигнал\nCtrl в повороте   занос",
                    "W / S   drive and reverse    A / D   steer\nE   enter / exit    G   horn\nHold Ctrl while turning to drift.")
                    or tr("В повороте удерживай «Занос».","Hold Drift while turning.")
            elseif selected==4 then
                guide.Text=input.KeyboardEnabled and tr("F  пульт   R  запуск   X  выход   C  вид   V  помехи\nМышь  обзор   W/S  тяга   A/D  вбок\nПробел/Ctrl  высота   Q  тормоз",
                    "F  console   R  launch   X  exit   C  view   V  feed\nMouse  aim   W/S  thrust   A/D  strafe\nSpace/Ctrl  height   Q  brake")
                    or tr("Стрелки — курс и высота, + / − — тяга. Отпусти для зависания.",
                    "Arrows: turn and climb. + / −: thrust. Release to hover.")
            elseif drone and not input.KeyboardEnabled then
                guide.Text=tr("Открой пульт у установки.\nСтрелки   поворот и высота    + / −   скорость",
                    "Open the console nearby.\nArrows   turn and climb    + / −   speed")
            else
                guide.Text=drone and tr("F   пульт   ·   R   запуск   ·   X   выход\nМышь   курс    Q   горизонт    ПКМ   курсор\nW / S   скорость    C   вид    V   помехи",
                    "F   console   ·   R   launch   ·   X   exit\nMouse   steer    Q   level    RMB   cursor\nW / S   speed    C   view    V   filter")
                    or tr("E   сесть / выйти   ·   в воздухе — прыжок\nW / S   тяга и тормоз    A / D   поворот\nПробел   набор высоты    Ctrl   снижение",
                    "E   enter / exit   ·   in flight — jump\nW / S   throttle and brake    A / D   turn\nSpace   climb    Ctrl   descend")
            end
        end
        local count=0
        for _,model in pairs(drone and remote.pads or slots) do
            if model.kind==selected then count=count+1 end
        end
        local quota="    "..count.."/5"
        if drone then
            action.Text=flying and tr("Завершить полёт   [X]","End flight   [X]")
                or (deployed and (remote.open and tr("Закрыть пульт   [F]","Close console   [F]")
                or tr("Пульт дрона   [F]","Drone controls   [F]")) or tr("Поставить установку","Deploy launcher"))
            action.BackgroundColor3=flying and rgb(144,64,49) or api.Colors.Accent
            status.Text=flying and tr("Камера на борту   /   игрок на месте","On board camera   /   player stationary")
                or (deployed and (remote.rig.spent and tr("Пусто   ·   F → R пополнить","Empty   ·   F → R to refill")
                    or tr("Готово   ·   нажми F рядом","Ready   ·   press F nearby"))
                or tr("Нужна ровная площадка","Find a level area"))
            if recall then
                recall.Visible=deployed and not flying
                recall.Text=tr("Новая установка здесь","New launcher here")..quota
            end
            if climb then climb.Visible=false descend.Visible=false end
            return
        end
        if recall then recall.Text=tr("Ещё один здесь","Spawn another")..quota end
        local flight=active and active.kind==2
        local boarding=slots[selected]~=nil
        local exit=tr("Выйти","Exit")
        if flight and motion.landing then exit=tr("Отменить посадку","Cancel landing")
        elseif flight and motion.air then exit=tr("Выпрыгнуть","Bail out") end
        action.Text=active and (exit.."   [E]") or (boarding and tr("Сесть обратно","Get back in")
            or (selected==2 and tr("Сесть в самолёт","Board plane") or tr("Сесть в бусик","Enter van")))
        action.BackgroundColor3=active and rgb(56,65,88) or api.Colors.Accent
        lightButton.Text=headlights and tr("Фары бусика   •   вкл.","Van lights   •   on")
            or tr("Фары бусика   •   выкл.","Van lights   •   off")
        lightButton.TextColor3=headlights and rgb(255,215,119) or api.Colors.Muted
        status.Text=active and (names[active.kind]..tr("   /   за рулём","   /   on board"))
            or (boarding and tr("На стоянке   ·   подойди и нажми E","Parked   ·   press E nearby")
            or tr("Гараж   /   готово","Garage   /   ready"))
        if recall then recall.Visible=not active and boarding end
        if not active and boarding and slots[selected].hit then
            action.Text=tr("Вызвать новый","Replace wreck")
            status.Text=tr("Разбит   ·   останется до замены","Wrecked   ·   stays until replaced")
            recall.Visible=false
        elseif selected==2 and scene.glide then
            action.Text=tr("Самолёт в полёте","Plane gliding")
            status.Text=tr("Пилот покинул кабину","Pilot bailed out")
            recall.Visible=false
        end
        if climb then climb.Visible=flight==true and input.TouchEnabled end
        if descend then descend.Visible=flight==true and input.TouchEnabled end
    end

    local function ground(p,len)
        return workspace:Raycast(p,-UP*len,ray)
    end
    remote=remoteControl(api,user,input,tr,avatar,filters,ground,overlap,buttons,
        function() return gui end,function() return closed or active~=nil or scene.chute~=nil or (battle and (battle.dead or battle.control or battle.ride or battle.station)) end,audio,slots)
    remote.kind=selected>=3 and selected or 3
    remote.scene=scene
    scene.changed=buttons
    local function dress()
        if active then undress() return end
        local char=user.Character
        local hum=char and char:FindFirstChildOfClass("Humanoid")
        if uniform and hum and hum.Health>0 and char.Parent then
            mask(char)
            follow(char)
        else undress() release() end
    end
    local function freeAt(floor,feet)
        local tall=math.max(3,feet+1.65)
        return #workspace:GetPartBoundsInBox(CF(floor+UP*(tall*.5+.32)),V(1.7,tall-.32,1.15),overlap)==0
    end
    local function yawAt(frame)
        local look=frame.LookVector
        return math.atan2(-look.X,-look.Z)
    end
    local function exitPoint(rig,m)
        local s=rig.scale
        local feet=height(m.hum,m.root,m.char)
        local x=rig.kind==1 and 2.85*s+1.65 or 1.34*s+1.6
        local z=rig.kind==1 and -2.02*s or 1.58*s
        local back=rig.kind==1 and 6.6*s+1.8 or 2.32*s+1.8
        local center=rig.base.Position
        local yaw=A(0,yawAt(rig.base),0)
        for _,offset in ipairs({V(-x,0,z),V(x,0,z),V(0,0,back),V(-x,0,back*.42),V(x,0,back*.42)}) do
            local dest=center+yaw:VectorToWorldSpace(offset)
            local hit=ground(dest+UP*2.35,5.25)
            if hit and hit.Normal.Y>.68 and freeAt(hit.Position,feet) then
                local point=hit.Position+UP*(feet+.06)
                local path=point-m.root.Position
                if not workspace:Raycast(m.root.Position,path,ray) then return CF(point)*yaw end
            end
        end
    end
    local function nearby(only)
        local char,hum,root=avatar()
        if not root then return end
        filters(char)
        local best,distance=nil,math.huge
        for _,rig in pairs(slots) do
            local kind=rig.kind
            if not rig.hit and not (rig==slots[2] and scene.glide) and (not only or kind==only) and rig.root.Parent==workspace then
                local foot=height(hum,root,char)
                local diff=rig.base:PointToObjectSpace(root.Position-UP*foot)
                local s=rig.scale
                local door=kind==1 and V(2.56*s,0,-2.05*s) or V(1.2*s,0,1.14*s)
                local tail=kind==1 and 6.38*s or 2.1*s
                local d=math.min((V(abs(diff.X),diff.Y,diff.Z)-door).Magnitude,
                    (diff-V(0,0,tail)).Magnitude,diff.Magnitude)
                if d<4.2 and abs(diff.Y)<2.6 and d<distance then
                    local path=rig.base.Position+UP*foot-root.Position
                    if path.Magnitude<.05 or not workspace:Raycast(root.Position,path,ray) then
                        best,distance=rig,d
                    end
                end
            end
        end
        return best
    end
    local function stopMotion()
        local m=motion
        active,motion=nil,nil
        audio:stop()
        release()
        if not m then return end
        if m.walk and m.hum.Parent and m.hum.WalkSpeed==m.boost then m.hum.WalkSpeed=m.walk end
        if m.driving and m.hum.Parent then m.hum:Move(ZERO,false) end
        if m.minZoom and user.CameraMinZoomDistance==m.zoom then user.CameraMinZoomDistance=m.minZoom end
        if m.vel then m.vel:Destroy() end
        if m.align then m.align:Destroy() end
        if m.attachment then m.attachment:Destroy() end
        if m.flight and m.hum.Parent then
            m.hum.PlatformStand=m.platform
            m.hum.AutoRotate=m.auto
            if m.root.Parent then
                m.root.AssemblyLinearVelocity=ZERO
                m.root.AssemblyAngularVelocity=ZERO
            end
        end
    end
    battle=battleMode(api,user,input,tr,scene,remote,slots,audio,avatar,ground,filters,
        function() return active end,function()
            undress()
            release()
            if active then
                local r,m=active,motion
                stopMotion()
                parkModel(r)
                if m and m.flight and m.air and m.root.Parent then scene:jump(m) end
            end
            if remote.flight and not remote.flight.shot then remote:command("abort") end
            buttons()
        end,save)
    scene.battle=battle
    local function clear()
        battle:reset(true)
        if battle.pilotHidden then release() battle.pilotHidden=nil end
        scene:reset()
        remote:clear()
        undress()
        stopMotion()
        for i,r in pairs(slots) do dispose(r) slots[i]=nil end
        if not closed then buttons() end
    end
    api:AddCleanup(function()
        closed=true
        clear()
        audio:destroy()
        dispose(display)
        if gui then gui:Destroy() end
    end)

    local function leave()
        local rig,m=active,motion
        local dest=exitPoint(rig,m)
        m.landing=false
        if not dest then
            buttons()
            api:Notify(tr("Нет свободного места для выхода. Переместись чуть дальше.",
                "Exit blocked. Move to a clear spot."),"warning")
            return
        end
        rig.spin=m.spin
        parkModel(rig)
        stopMotion()
        if rig.kind==1 then
            audio:one("handle",.84,1.1,0,.43)
            audio:one("door",.9,.94,.33)
        else
            audio:one("fabric",.75,.93)
        end
        m.root.CFrame=dest
        m.root.AssemblyLinearVelocity=ZERO
        m.root.AssemblyAngularVelocity=ZERO
        buttons()
    end
    local function requestExit()
        local m=motion
        if m.landing then m.landing=false audio:one("chime",.85,.78) buttons() return end
        local feet=height(m.hum,m.root,m.char)
        local hit=ground(m.root.Position,feet+.32)
        if m.flight and not hit then
            local rig=active
            local speed=math.max(m.speed,27)
            rig.pilot.Parent=nil
            local contact=RaycastParams.new()
            contact.FilterType=Enum.RaycastFilterType.Exclude
            contact.FilterDescendantsInstances={m.char}
            contact.RespectCanCollide=true
            scene.glide={rig=rig,t=0,ray=contact,yaw=m.yaw,pitch=m.pitch,roll=m.roll,speed=speed,
                v=rig.base.LookVector*speed+UP*m.lift}
            stopMotion()
            scene:jump(m)
            buttons()
            return
        end
        if not hit or hit.Normal.Y<.66 or (m.flight and (m.speed>1 or abs(m.lift)>.8)) then
            if m.flight then
                m.landing=true
                audio:one("chime",1,1.13)
                buttons()
            else
                api:Notify(tr("Выйти можно на ровной земле.","Exit on level ground."),"info")
            end
            return
        end
        active.base=CF(hit.Position)*A(0,m.yaw,0)
        if not m.flight then
            local f=active.base.LookVector
            active.base=CFrame.lookAt(hit.Position,hit.Position+f,hit.Normal)
        end
        leave()
    end
    local function startFlight(m)
        local root,hum=m.root,m.hum
        m.auto,m.platform=hum.AutoRotate,hum.PlatformStand
        m.flight=true
        m.attachment=make("Attachment",root,{Name="TCK_Motor"})
        m.vel=make("LinearVelocity",root,{Name="TCK_Thrust",Attachment0=m.attachment,
            RelativeTo=Enum.ActuatorRelativeTo.World,VelocityConstraintMode=Enum.VelocityConstraintMode.Vector,
            ForceLimitsEnabled=false,VectorVelocity=ZERO})
        m.align=make("AlignOrientation",root,{Name="TCK_Rudder",Attachment0=m.attachment,
            Mode=Enum.OrientationAlignmentMode.OneAttachment,CFrame=A(0,m.yaw,0),
            MaxTorque=1000000,MaxAngularVelocity=7,Responsiveness=26})
        hum.AutoRotate=false
        hum.PlatformStand=true
        root.AssemblyLinearVelocity=ZERO
        root.AssemblyAngularVelocity=ZERO
    end
    local function crash(rig,m,hit)
        stopMotion()
        scene:blast(packHit(hit.Position,hit.Normal),rig)
        if m.flight and m.air and m.root.Parent and not (hit.Normal.Y>.65) then scene:jump(m) end
        buttons()
    end
    local function drive(dt,rig,m)
        local hum,root,char=m.hum,m.root,m.char
        local pos=root.Position
        local s=rig.scale
        if (pos-m.pos).Magnitude>14 then
            m.pos,m.yaw,m.last=pos,yawAt(root.CFrame),nil
            m.speed,m.brake=0,0
        end
        local delta=pos-m.pos
        m.pos=pos
        local travel=V(delta.X,0,delta.Z)
        local travelled=travel.Magnitude
        if travelled<math.max(.0005,dt*.12) then travelled=0 end
        local forward=V(-math.sin(m.yaw),0,-math.cos(m.yaw))
        local function key(k) return input:IsKeyDown(k) and 1 or 0 end
        local gas,back=key(Enum.KeyCode.W),key(Enum.KeyCode.S)
        local left,right=key(Enum.KeyCode.A),key(Enum.KeyCode.D)
        local driving=gas+back+left+right>0 and not input:GetFocusedTextBox()
            and not remote.unfocused and not remote.inMenu
        local steer=0
        if driving then
            steer=(left-right)*.6
        elseif travelled>0 then
            -- Follow the actual path on touch and gamepads, including reversing.
            local diff=math.atan2(-travel.X,-travel.Z)-m.yaw
            local facing=math.cos(diff)
            if facing<-.68 then m.backing=true
            elseif facing>-.2 then m.backing=false end
            if m.backing then diff=diff+pi end
            steer=clamp(math.atan2(math.sin(diff),math.cos(diff))*1.65,-.6,.6)
            if m.backing then steer=-steer end
        end
        m.steer=damp(m.steer,steer,11,dt)
        -- Bicycle model. Steering on the spot moves the front wheels only.
        local distance=travelled>0 and travel:Dot(forward) or 0
        if not driving and travelled>0 then
            distance=m.backing and -travelled or travelled
        end
        if hum.FloorMaterial~=material.Air then
            m.yaw=m.yaw+distance*math.tan(m.steer)/(7.74*s)
        end
        local skid=(input:IsKeyDown(Enum.KeyCode.LeftControl) or scene.slide) and abs(m.speed)>12
        m.slip=damp(m.slip or 0,skid and m.steer*1.35 or 0,skid and 4 or 5.4,dt)
        local angle=m.yaw-m.slip
        local fwd=V(-math.sin(m.yaw),0,-math.cos(m.yaw))
        if skid and not m.skid then audio:one("brake",.75,1.18) end
        m.skid=skid
        if driving then
            hum:Move(V(-math.sin(angle),0,-math.cos(angle))*(gas-back),false)
        elseif m.driving then
            hum:Move(ZERO,false)
        end
        m.driving=driving
        local foot=height(hum,root,char)
        local floor=pos-UP*foot
        local normal=UP
        if hum.FloorMaterial~=material.Air then
            local hit=workspace:Raycast(pos,-UP*(foot+1.15),ray)
            if hit and hit.Normal.Y>.56 and abs(hit.Position.Y-floor.Y)<1.12 then
                floor=hit.Position
                normal=hit.Normal
            end
        end
        m.normal=m.normal:Lerp(normal,m.last and (1-math.exp(-17*dt)) or 1).Unit
        local along=fwd-m.normal*fwd:Dot(m.normal)
        local base=CFrame.lookAt(floor,floor+along,m.normal)
        if not driving and skid then base=base*A(0,m.slip,0) end
        rig.base=base
        local speed=clamp(distance/dt,-100,100)
        local previous=m.speed
        -- Hold the body clear of placed walls even at walking speed.
        local heading=driving and gas-back or speed
        if abs(heading)>.01 and normal.Y>.72 then
            local sign=heading>0 and 1 or -1
            local reach=sign*(5.94*s+travelled+.12)
            local wall=workspace:Blockcast(base*CF(0,2.2*s,0),V(4.4,2.31,.16)*s,base.LookVector*reach,ray)
            if wall and abs(wall.Normal.Y)<.48 and abs(wall.Normal:Dot(fwd))>.09 then
                local retreat=math.max(0,5.94*s+.14-wall.Distance)
                local correction=-fwd*(sign*retreat)
                root.CFrame=root.CFrame+correction
                root.AssemblyLinearVelocity=ZERO
                hum:Move(ZERO,false)
                rig.base,base,m.pos=base+correction,base+correction,root.Position
                previous,speed,distance,m.slip,m.brake=0,0,0,0,.3
            end
        end
        m.speed=damp(previous,speed,14,dt)
        local decel=(abs(previous)-abs(m.speed))/dt
        m.brake=math.max(m.brake-dt,0)
        if skid or (decel>12 and abs(previous)>2) then m.brake=.32 end
        m.spin=(m.spin-distance/(rig.radius*s))%(2*pi)
        m.roll=damp(m.roll,clamp(-m.steer*m.speed*.005,-.043,.043),9,dt)
        m.pitch=damp(m.pitch,clamp((m.speed-previous)/dt*.00048,-.033,.033),10,dt)
        illuminate(rig,headlights,m.brake>0,m.speed< -1.5)

        -- Не двигаем сотни неподвижных деталей, когда игрок стоит.
        if not m.last or (m.last.Position-floor).Magnitude>.0003
            or (m.last.LookVector-base.LookVector).Magnitude>.0003
            or (m.last.UpVector-base.UpVector).Magnitude>.0003
            or abs(m.lastSteer-m.steer)>.0005 or abs(m.lastSpin-m.spin)>.0005
            or abs(m.lastRoll-m.roll)>.0003 or abs(m.lastPitch-m.pitch)>.0003 then
            wheelPose(rig,base,m.spin,m.steer,m.pitch,m.roll)
            m.last,m.lastSteer,m.lastSpin=base,m.steer,m.spin
            m.lastRoll,m.lastPitch=m.roll,m.pitch
        end

    end
    local function fly(dt,rig,m)
        local pos=m.root.Position
        local foot=height(m.hum,m.root,m.char)
        local hit=ground(pos,1000+foot)
        local alt=hit and pos.Y-hit.Position.Y-foot or nil
        local overLand=hit and hit.Normal.Y>.66
        local canSteer=not m.landing and not input:GetFocusedTextBox()
        local function key(code)
            return canSteer and input:IsKeyDown(code) and 1 or 0
        end
        local keys=Enum.KeyCode
        local turn=key(keys.A)-key(keys.D)
        local gas,brake=key(keys.W),key(keys.S)
        local up=key(keys.Space)-math.max(key(keys.LeftControl),key(keys.RightControl))
        if canSteer and input.TouchEnabled then
            if m.up then up=1 elseif m.down then up=-1 end
            local steer=m.hum.MoveDirection
            if gas==0 and turn==0 and steer and steer.Magnitude>.15 then
                local delta=math.atan2(-steer.X,-steer.Z)-m.yaw
                turn=clamp(math.atan2(math.sin(delta),math.cos(delta))*2,-1,1)
                gas=math.max(0,math.cos(delta))*steer.Magnitude
            end
        end
        if m.landing and (not overLand or (alt and alt<-.65)) then
            m.landing=false
            buttons()
            api:Notify(tr("Нужна ровная площадка под самолётом.","Find level ground below the plane."),"warning")
        end
        m.turn=damp(m.turn,turn,7,dt)
        m.yaw=m.yaw+m.turn*dt*1.72
        local orientation=A(0,m.yaw,0)
        local forward=orientation.LookVector
        local airborne=not alt or alt>.42 or up>0
        local target=gas*(airborne and 91 or 26)*(rig.power or 1)
        m.speed=damp(m.speed,(brake>0 or m.landing) and 0 or target,
            (brake>0 or m.landing) and 4.5 or (target>m.speed and 1.65 or 1.28),dt)
        if m.speed<.015 then m.speed=0 end
        local vertical=up*30*(rig.power or 1)
        if airborne and (rig.port or rig.starboard) then vertical=vertical*.42-9 end
        if m.landing then vertical=m.speed>3 and 0 or -14 end
        -- Flare before touchdown, including when Ctrl remains held.
        if overLand and alt<10 then
            local limit=-math.max(1.6,alt*2.85)
            vertical,m.lift=math.max(vertical,limit),math.max(m.lift,limit)
        end
        if alt then
            vertical=math.max(vertical,clamp((.045-alt)*5.5,-30,8))
        elseif vertical<0 then
            vertical=0
        end
        if vertical>0 and workspace:Raycast(pos,UP*3.1,ray) then vertical=0 end
        if m.speed>.05 then
            local travel=forward*(2.85*rig.scale+m.speed*.22)
            local obstacle=workspace:Blockcast(CF(pos-UP*(foot-1.6*rig.scale))*orientation,
                V(2.12,1.9,.45)*rig.scale,travel,ray)
            if obstacle then
                if m.speed>41 and abs(obstacle.Normal.Y)<.48 and abs(obstacle.Normal:Dot(forward))>.55 and obstacle.Distance<2.85*rig.scale+m.speed*dt then
                    crash(rig,m,obstacle)
                    return
                elseif m.speed<=41 or abs(obstacle.Normal:Dot(forward))<=.55 then
                    m.speed=math.min(m.speed,math.max(0,(obstacle.Distance-2.85*rig.scale)*4))
                end
            end
        end
        m.lift=damp(m.lift,vertical,8,dt)
        if alt then m.lift=math.max(m.lift,clamp((.025-alt)*6,-30,7)) end
        if not alt and m.lift<0 then m.lift=0 end
        m.vel.VectorVelocity=forward*m.speed+UP*m.lift
        m.align.CFrame=orientation
        local nextAir=not alt or alt>.32
        if m.air~=nextAir then m.air=nextAir buttons() end
        m.alt=alt
        if alt and alt>1.3 then m.wasFlying=true end
        if m.wasFlying and alt and alt<.28 then
            m.wasFlying=false
            audio:one("touchdown",clamp(.5+abs(m.lift)*.035,.5,1),.87,0,1.25)
        end
        local liftFactor=alt and clamp(alt/3,0,1) or 1
        m.pitch=damp(m.pitch,clamp(m.lift*.017,-.25,.32)*liftFactor,6,dt)
        m.roll=damp(m.roll,(m.turn*.44+(rig.bankLoss or 0))*liftFactor,6,dt)
        rig.angle=(rig.angle+dt*(6.35+.19*m.speed+abs(m.lift)*.24))%(pi*2)
        rig.base=CF(pos-UP*foot)*orientation
        planePose(rig,rig.base,m.pitch,m.roll)
        vortices(rig,m.air and m.speed>34)
        if m.landing and overLand and not nextAir and m.speed<=1 and abs(m.lift)<=.8 then
            m.landing=false
            requestExit()
        end
    end

    local function update(dt)
        local char,hum,root=avatar()
        local rig,m=active,motion
        if not root or root~=m.root or hum~=m.hum or char~=m.char or rig.root.Parent~=workspace then
            stopMotion()
            slots[rig.kind]=nil
            dispose(rig)
            buttons()
            return
        end
        dt=clamp(dt,.001,.1)
        if m.flight then
            if not m.vel.Parent or not m.align.Parent then clear() return end
            fly(dt,rig,m)
        else
            drive(dt,rig,m)
        end
        if active then mask(char) end
    end
    local view=1
    local angles={V(.88,.31,-.59),V(1,.055,0),V(-.84,.32,.61),V(0,.27,1)}
    local function reframe()
        if not cam then return end
        local px=viewport.AbsoluteSize
        local aspect=px.Y>1 and math.max(.6,px.X/px.Y) or 2
        local centre=selected==4 and .81 or selected==3 and 1.65 or selected==2 and 2.26 or 2.52
        local shift=selected==1 and .57 or .34
        local target=V(0,centre-(view==2 and .06 or shift),0)
        local dist=selected==2 and math.max(15.1,23/aspect) or math.max(20.3,30.9/aspect)
        if selected==4 then dist=math.max(6.6,9.7/aspect) end
        if selected==3 then dist=math.max(13,20.5/aspect) end
        local angle=angles[view]
        if view==1 and selected==2 then angle=V(.74,.37,-1)
        elseif view==1 and selected>=3 then angle=V(.74,.61,-1) end
        if viewLabel then viewLabel.Text=string.format("%02d   /   04    ›",view) end
        cam.CFrame=CFrame.lookAt(target+angle.Unit*dist,target)
    end
    local function refreshDisplay()
        if not viewport then return end
        local nextRig=newRig(selected,striped,1,true)
        nextRig.root.Parent=viewport
        illuminate(nextRig,selected==2 or headlights,false,false)
        if display then dispose(display) end
        display=nextRig
        badge.Text=selected==4 and "04   /   FPV" or selected==3 and "03   /   GERAN" or selected==2 and "02   /   BIPLANE" or "01   /   VAN"
        reframe()
    end
    local function gallery()
        local panel=api:CreateLabel("",{Id="garage_preview"})
        panel.Size=UDim2.new(1,0,0,202)
        panel.BackgroundTransparency=0
        panel.BackgroundColor3=rgb(36,55,72)
        panel.ClipsDescendants=true
        make("UICorner",panel,{CornerRadius=UDim.new(0,10)})
        make("UIGradient",panel,{Rotation=64,Color=ColorSequence.new(rgb(86,112,137),ink)})
        for j=0,5 do
            make("Frame",panel,{Size=UDim2.new(1,0,0,1),Position=UDim2.fromScale(0,.67+.011*j*j),
                BorderSizePixel=0,BackgroundColor3=muted,BackgroundTransparency=.87})
        end
        for j=-4,4 do
            make("Frame",panel,{Size=UDim2.new(0,1,0,91),Position=UDim2.fromScale(.5+j*.135,.65),
                Rotation=-j*9,BorderSizePixel=0,BackgroundColor3=muted,BackgroundTransparency=.91})
        end
        local shadow=make("Frame",panel,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.79),
            Size=UDim2.fromScale(.47,.067),BorderSizePixel=0,BackgroundColor3=black,BackgroundTransparency=.53})
        make("UICorner",shadow,{CornerRadius=UDim.new(1,0)})
        viewport=make("ViewportFrame",panel,{Name="TCK_View",BackgroundTransparency=1,
            Size=UDim2.new(1,0,1,-14),Position=UDim2.fromOffset(0,7),
            LightDirection=V(-.63,-1,.54),Ambient=rgb(164,173,196),LightColor=rgb(255,246,230)})
        cam=make("Camera",viewport,{FieldOfView=29})
        viewport.CurrentCamera=cam
        badge=make("TextLabel",panel,{Text="",TextColor3=mint,TextSize=12,
            BackgroundTransparency=1,Font=Enum.Font.GothamBold,Size=UDim2.fromOffset(112,25),
            Position=UDim2.fromOffset(12,2),TextXAlignment=Enum.TextXAlignment.Left})
        viewLabel=make("TextLabel",panel,{Text="",TextColor3=ink,TextSize=13,
            BackgroundTransparency=1,Font=Enum.Font.Code,Size=UDim2.fromOffset(105,25),
            Position=UDim2.new(1,-117,0,2),TextXAlignment=Enum.TextXAlignment.Right})
        local click=make("TextButton",panel,{Size=UDim2.fromScale(1,1),Text="",
            Name="ChangeView",BackgroundTransparency=1,AutoButtonColor=false})
        make("TextLabel",click,{Text=tr("Сменить ракурс   ›","Change view   ›"),
            TextColor3=rgb(186,201,224),Size=UDim2.fromOffset(145,24),
            BackgroundTransparency=1,Font=Enum.Font.GothamMedium,TextSize=12,
            TextXAlignment=Enum.TextXAlignment.Right,Position=UDim2.new(1,-157,1,-26)})
        api:Connect(click.Activated,function()
            view=view%#angles+1
            audio:one("click",.8,1.08)
            reframe()
        end)
        api:Connect(viewport:GetPropertyChangedSignal("AbsoluteSize"),reframe)
        reframe()
        refreshDisplay()
    end

    -- Управление доступно и в штатном меню клавиш AXAHUB.
    local previewOK=pcall(gallery)
    if not previewOK then
        if viewport then viewport.Visible=false end
        viewport,cam=nil,nil
        api:Notify(tr("Предпросмотр недоступен. Кнопки работают.",
            "Preview unavailable. Controls are still active."),"warning")
    end

    local function choose(kind)
        if remote.open then remote:command("close") end
        selected=kind
        if kind>=3 then remote:selectPad(kind) end
        audio:prepare(kind)
        audio:one("click")
        if selector then selector:Set(kind,false) end
        refreshDisplay()
        save()
        buttons()
    end
    local serial=0
    local function promote(r)
        if not r or slots[r.kind]==r then return end
        for key,obj in pairs(slots) do
            if obj==r then
                local previous=slots[r.kind]
                slots[key],slots[r.kind]=nil,obj
                if previous then slots[10+previous.serial]=previous end
                return
            end
        end
    end
    local function board(kind,bring)
        if battle.dead or battle.control or battle.ride or battle.station then return end
        if closed or active or remote.flight or scene.chute or kind>=3 or (kind==2 and scene.glide) then return end
        local char,hum,root=avatar()
        if not root or hum.PlatformStand then
            api:Notify(tr("Сначала встань на ноги.","Stand up before boarding."),"info")
            return
        end
        filters(char)
        if not bring then promote(nearby(kind)) end
        local rig=slots[kind]
        local feet=height(hum,root,char)
        local fresh=bring or not rig or rig.hit~=nil
        if not fresh and nearby(kind)~=rig then
            api:Notify(tr("Подойди ближе или нажми «Ещё один здесь».","Move closer or choose Spawn another."),"info")
            return
        end
        local point=fresh and root.Position or (rig.base.Position+UP*feet)
        local hit=ground(point,feet+.95)
        if not hit or hit.Normal.Y<.66 or (not fresh and not freeAt(hit.Position,feet)) then
            api:Notify(tr("Нужна ровная свободная площадка.","Find a clear level spot."),"warning")
            return
        end
        local yaw=yawAt(fresh and root.CFrame or rig.base)
        if fresh then
            local replacement=newRig(kind,striped,scale(kind),false)
            if rig and rig.hit and not bring then dispose(rig)
            elseif rig then
                slots[10+rig.serial]=rig
                local n,oldest=0,nil
                for key,obj in pairs(slots) do
                    if key>2 and obj.kind==kind then
                        n=n+1
                        if not oldest or key<oldest then oldest=key end
                    end
                end
                if n>=5 then dispose(slots[oldest]) slots[oldest]=nil end
            end
            serial=serial+1
            replacement.serial=serial
            rig=replacement
            slots[kind]=rig
        end
        if selected~=kind then choose(kind) end
        rig.base=CF(hit.Position)*A(0,yaw,0)
        if not fresh then
            root.CFrame=CF(hit.Position+UP*(feet+.045))*A(0,yaw,0)
            root.AssemblyLinearVelocity=ZERO
            root.AssemblyAngularVelocity=ZERO
        end
        battle:off()
        active=rig
        undress()
        motion={char=char,hum=hum,root=root,pos=root.Position,yaw=yaw,spin=rig.spin or 0,steer=0,
            audioAge=0,reverseAt=0,lastSpeed=0,
            normal=UP,pitch=0,roll=0,speed=0,brake=0,lift=0,turn=0}
        local m=motion
        if kind==2 then
            rig.pilot.Parent=rig.root
            illuminate(rig,true,false,false)
            startFlight(m)
            planePose(rig,rig.base,0,0)
        else
            m.walk=hum.WalkSpeed
            m.boost=math.max(48,m.walk)
            hum.WalkSpeed=m.boost
            wheelPose(rig,rig.base,m.spin,0,0,0)
        end
        rig.root.Parent=workspace
        if user.CameraMode~=Enum.CameraMode.LockFirstPerson then
            local zoom=math.min(user.CameraMaxZoomDistance,rig.scale*(kind==1 and 10 or 9))
            if zoom>user.CameraMinZoomDistance then
                m.minZoom=user.CameraMinZoomDistance
                user.CameraMinZoomDistance=zoom
                m.zoom=user.CameraMinZoomDistance
            end
        end
        update(1/60)
        if active==rig then
            audio:stop()
            if kind==1 then
                audio:one("door",1,1.03)
                audio:one("ignition",1,.94,.24,2.25)
            else
                audio:one("relay")
                audio:one("ignition",.76,.78,.08,1.61)
            end
        end
        buttons()
    end

    local function fail(err)
        clear()
        api:Notify(tr("Транспорт остановлен. ","Vehicle stopped. ")..tostring(err):sub(1,140),"error")
    end
    local function interact(fromMenu,bring)
        if closed then return false end
        if active then
            local char,hum,root=avatar()
            if root~=motion.root then clear() return false end
            requestExit()
            return true
        end
        if remote.flight then
            if fromMenu then remote:command("abort") end
            return fromMenu
        end
        if fromMenu and selected>=3 then
            remote:command((bring or not remote.rig or remote.rig.kind~=selected) and "deploy" or "panel")
            return true
        end
        if remote.open then return false end
        if fromMenu then board(selected,bring) return true end
        local rig=nearby()
        if not rig then return false end
        board(rig.kind,false)
        return true
    end
    local function safeAction(fromMenu,bring)
        local ok,used=pcall(interact,fromMenu,bring)
        if not ok then fail(used) return false end
        return used
    end
    local function honk()
        if closed or not active or active.kind~=1 or volume==1 then return false end
        scene:event(2)
        audio:one("horn",1,.94)
        return true
    end
    local function hotkey(k,processed)
        if closed or processed or input:GetFocusedTextBox() then return false end
        local key,keys=k.KeyCode,Enum.KeyCode
        if remote.flight then
            if key==keys.X then remote:command("abort")
            elseif key==keys.C then remote:command("view")
            elseif key==keys.V then remote:command("filter")
            elseif key==keys.Q then remote:command("level")
            else return false end
        elseif not active and not remote.open and battle:key(key) then return true
        elseif key==keys.G then
            -- Let AXAHUB handle its own bindings even if the user rebinds the menu.
            honk()
            return false
        elseif key==keys.F and (remote.open or remote:near(true)) then
            if selected~=remote.rig.kind then choose(remote.rig.kind) end
            remote:command("panel")
        elseif key==keys.R and remote.open then remote:command("launch")
        elseif key==keys.E then return safeAction(false,false)
        else return false end
        return true
    end
    if api.SetInputInterceptor then api:SetInputInterceptor(hotkey)
    else api:Connect(input.InputBegan,hotkey) end

    selector=api:CreateDropdown(tr("Транспорт","Vehicle"),names,selected,function(_,kind)
        if active or remote.flight then
            selector:Set(selected,false)
            api:Notify(remote.flight and tr("Заверши полёт по X.","Press X to end the flight.")
                or tr("Сначала выйди по E.","Press E to exit first."),"info")
        else choose(kind) end
    end,{Id="vehicle"})
    action=api:CreateButton(tr("Сесть","Enter"),function() safeAction(true,false) end,
        {Id="van",Color=api.Colors.Accent,AutoButtonColor=true,TextSize=16})
    status=api:CreateLabel("",{Id="van_state"})
    status.Size=UDim2.new(1,0,0,24)
    local net,netLabel,toggleSync
    local function syncCaption()
        toggleSync.Text=net and tr("Синхронизация   ·   ВКЛ","Sync   ·   ON") or tr("Синхронизация   ·   ВЫКЛ","Sync   ·   OFF")
        toggleSync.TextColor3=net and mint or ink
    end
    local function setSync(enabled)
        if net then
            local old=net
            net=nil
            old:shutdown()
        end
        netLabel.TextColor3=api.Colors.Muted
        netLabel.Text=tr("Локально   ·   только мои объекты","Local   ·   my objects only")
        if enabled and not closed then
            netLabel.Text=tr("Подключаюсь к гаражу…","Connecting to garage…")
            local ok,link=pcall(networkScene,api,user,scene,audio,tr,netLabel,scene.sharedState,scene.sharedHit)
            if ok then net=link else netLabel.Text=tr("Локально   ·   ошибка запуска","Local   ·   connection failed") end
        end
        syncCaption()
    end
    toggleSync=api:CreateButton("",function() setSync(not net) end,
        {Id="garage_toggle",Size=UDim2.new(1,0,0,38),AutoButtonColor=true})
    netLabel=api:CreateLabel("",{Id="garage_sync"})
    netLabel.Size=UDim2.new(1,0,0,26)
    -- Releasing the pointer must work even when the hub hotkey was rebound.
    local ancestor=status.Parent
    while ancestor and ancestor.Name~="MainFrame" do ancestor=ancestor.Parent end
    remote.menu=ancestor
    remote.sensitivity=gains[sensitivity]
    if input.MouseEnabled then
        api:CreateDropdown(tr("Чувствительность дронов","Drone sensitivity"),
            {"55 %","78 %","100 %","135 %","175 %"},sensitivity,function(_,index)
                if closed or not gains[index] then return end
                sensitivity=index
                remote.sensitivity=gains[index]
                save()
            end,{Id="geran_sensitivity"})
    end
    recall=api:CreateButton(tr("Ещё один здесь","Spawn another"),function()
        if not active then safeAction(true,true) end
    end,{Id="garage_recall",AutoButtonColor=true,Size=UDim2.new(1,0,0,36)})
    refillButton=api:CreateButton(tr("Пополнить установку","Refill launcher"),function()
        if not closed and not active and not remote.flight and remote.rig and selected==remote.rig.kind then
            remote:command("refill")
        end
    end,{Id="launcher_refill",Size=UDim2.new(1,0,0,36)})
    removePad=api:CreateButton(tr("Убрать установку","Remove launcher"),function()
        if not closed and not active and not remote.flight then remote:command("remove") end
    end,{Id="geran_remove",Size=UDim2.new(1,0,0,36)})
    skinButton=api:CreateButton(tr("Надеть форму","Wear uniform"),function()
        uniform=not uniform
        audio:one("fabric",1,uniform and .94 or 1.09)
        if uniform then audio:one("relay",.7,.84,.35) end
        if not uniform then
            undress()
            if not active then release() end
        end
        buttons()
    end,{Id="local_uniform",Size=UDim2.new(1,0,0,36)})
    api:CreateDropdown(tr("Громкость аддона","Addon volume"),
        {tr("Выкл.","Off"),"25 %","50 %","75 %","100 %"},volume,function(_,index)
            if closed or not levels[index] then return end
            volume=index
            audio:set(levels[volume],selected)
            buttons()
            save()
        end,{Id="garage_audio"})
    local function rebuildOne(key,old)
        local kind=old.kind
        if old.hit or (key==2 and scene.glide) then return end
        local replacement=newRig(kind,striped,scale(kind),false)
        replacement.base,replacement.spin=old.base,old.spin
        replacement.id,replacement.serial=old.id,old.serial
        glassState(replacement,old.glass)
        if kind==2 then airframe(replacement,old.wear) end
        if old==active then
            motion.last=nil
            active=replacement
            replacement.root.Parent=workspace
            update(1/60)
        else parkModel(replacement) end
        slots[key]=replacement
        dispose(old)
    end
    local function rebuild(kind)
        for key,r in pairs(slots) do if r.kind==kind then rebuildOne(key,r) end end
    end
    api:CreateDropdown(tr("Окраска бусика","Van paint"),{tr("Чёрная","Black"),tr("Зелёная","Green")},
        striped and 2 or 1,function(_,index)
            striped=index==2
            audio:one("click",1,.91)
            rebuild(1)
            if selected==1 then refreshDisplay() end
            save()
        end,{Id="van_paint"})
    lightButton=api:CreateButton(tr("Фары бусика","Van lights"),function()
        headlights=not headlights
        audio:one("relay",1,headlights and 1.11 or .87)
        buttons()
        if display and selected==1 then illuminate(display,headlights,false,false) end
        if active and active.kind==1 then illuminate(active,headlights,active.stop,active.reverse) end
        save()
    end,{Id="van_lights",AutoButtonColor=true,Size=UDim2.new(1,0,0,36)})
    sizeMenu=api:CreateDropdown(tr("Масштаб авто и самолёта","Van and plane scale"),{"100 %","85 %","70 %","115 %"},size,
        function(_,index)
            local damaged=false
            for _,vehicle in pairs(slots) do if vehicle.hit then damaged=true break end end
            if active or scene.glide or damaged then
                sizeMenu:Set(size,false)
                api:Notify(tr("Освободи транспорт и убери обломки.","Exit and clear wrecks before resizing."),"info")
                return
            end
            size=index
            audio:one("click")
            rebuild(1)
            rebuild(2)
            save()
        end,{Id="van_size"})
    api:CreateButton(tr("Очистить стоянку","Clear parking"),function()
        if scene.chute or scene.glide then
            api:Notify(tr("Дождись приземления.","Wait for landing."),"info")
        elseif remote.flight then api:Notify(tr("Сначала заверши полёт по X.","Press X to end the flight."),"info")
        elseif active then api:Notify(tr("Сначала выйди по E.","Press E to exit first."),"info")
        else clear() audio:one("relay",.85,.8) end
    end,{Id="garage_clear",Size=UDim2.new(1,0,0,36)})
    guide=api:CreateLabel("",{Id="flight_guide"})
    guide.Size=UDim2.new(1,0,0,68)

    local function state()
        local f,r=remote.flight,remote.rig
        scene.moving=active~=nil or battle.control or battle.ride or battle.w>0 or (f and not f.shot)
            or (battle.autoNext and scene.now<battle.autoNext+.26)
        local m=motion or {}
        local s={a=active and active.kind or 0,z=size,u=uniform,c=scene.chute~=nil,b=striped,l=headlights,
            br=(m.brake or 0)>0,rv=(m.speed or 0)<-1.5,
            v=vehiclePacket(slots[1],active==slots[1] and motion or nil),
            p=vehiclePacket(slots[2],scene.glide or (active==slots[2] and motion or nil))}
        if r then
            local mode=(r.spent or (f and f.shot)) and 2 or (f and 1 or 0)
            s.d={i=r.id,k=r.kind,m=mode,f=encodeFrame(r.base)}
            if mode==1 then s.d.fly=encodeFrame(f.frame) end
        end
        local parked={}
        for key,obj in pairs(slots) do
            if key>2 then
                local entry=vehiclePacket(obj)
                entry.k=obj.kind
                parked[#parked+1]=entry
            end
        end
        for _,pad in ipairs(remote.pads) do
            if pad~=r then
                parked[#parked+1]={i=pad.id,k=pad.kind,m=pad.spent and 2 or 0,f=encodeFrame(pad.base)}
            end
        end
        if #parked>0 then s.fleet=parked end
        s.kit=battle:state()
        if scene.last and scene.now<scene.untilTime then s.e=scene.last end
        return s
    end
    local function onHit(kind,x)
        local r
        for _,obj in pairs(slots) do if obj.kind==kind and obj.id==x.i then r=obj break end end
        if not r then return end
        if r.hit then
            if x.h2 and not r.hit2 then scene:blast(x.h2,r) end
            return
        end
        local m=active==r and motion
        if m then stopMotion() end
        if r==slots[2] then scene.glide=nil end
        r.base=decodeFrame(x.f)
        if kind==1 then wheelPose(r,r.base,0,0,0,0)
        else planePose(r,r.base,0,0) end
        scene:blast(x.h,r)
        if x.h2 then scene:blast(x.h2,r) end
        if m and m.flight and m.air and m.root.Parent then scene:jump(m) end
        buttons()
    end
    function scene.activity()
        return active or remote.flight or battle.control or battle.ride or battle.station or battle.w
    end
    scene.sharedState,scene.sharedHit=state,onHit
    setSync(false)
    api:AddCleanup(function() if net then net:shutdown() net=nil end end)

    local function cockpit()
        local parent=api:GetPlayerGui()
        if not parent then return end
        gui=make("ScreenGui",parent,{Name="TCK_Instruments",IgnoreGuiInset=true,ResetOnSpawn=false,DisplayOrder=2})
        pcall(function() gui.ScreenInsets=Enum.ScreenInsets.None end)
        prompt=make("TextButton",gui,{Name="Interact",AnchorPoint=Vector2.new(.5,1),
            Position=UDim2.new(.5,0,1,-78),Size=UDim2.fromOffset(238,34),
            Font=Enum.Font.GothamBold,TextSize=14,Text="",TextColor3=ink,Visible=false,
            BackgroundColor3=rgb(31,32,49),BackgroundTransparency=.09,BorderSizePixel=0})
        make("UICorner",prompt,{CornerRadius=UDim.new(0,10)})
        make("UIStroke",prompt,{Color=rgb(146,116,250),Thickness=1,Transparency=.25,
            ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
        instruments=make("TextLabel",prompt,{Name="Flight",BackgroundColor3=rgb(23,25,40),
            Position=UDim2.fromOffset(0,-46),Size=UDim2.fromOffset(238,42),BackgroundTransparency=.13,
            TextColor3=rgb(193,224,255),Font=Enum.Font.GothamMedium,BorderSizePixel=0,
            Text="",TextSize=12,Visible=false})
        make("UICorner",instruments,{CornerRadius=UDim.new(0,9)})
        hornButton=make("TextButton",gui,{Name="Horn",AnchorPoint=Vector2.new(.5,1),
            Position=UDim2.new(.5,0,1,-166),Size=UDim2.fromOffset(137,34),
            Text=(input.KeyboardEnabled and "[ G ]   " or "")..tr("Сигнал","Horn"),
            TextColor3=mint,TextSize=14,Font=Enum.Font.GothamBold,Visible=false,
            BackgroundColor3=navy,BackgroundTransparency=.1,BorderSizePixel=0})
        make("UICorner",hornButton,{CornerRadius=UDim.new(0,10)})
        api:Connect(hornButton.Activated,honk)
        api:Connect(prompt.Activated,function() safeAction(false,false) end)
        remotePrompt=make("TextButton",gui,{Name="GeranConsole",AnchorPoint=Vector2.new(.5,1),
            Position=UDim2.new(.5,0,1,-78),Size=UDim2.fromOffset(238,34),BorderSizePixel=0,
            BackgroundColor3=navy,TextColor3=mint,TextSize=14,Font=Enum.Font.GothamBold,
            Text=(input.KeyboardEnabled and "[ F ]   " or "")..tr("Пульт дрона","Drone console"),Visible=false})
        make("UICorner",remotePrompt,{CornerRadius=UDim.new(0,10)})
        make("UIStroke",remotePrompt,{Color=mint,Thickness=1,Transparency=.32,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
        api:Connect(remotePrompt.Activated,function()
            if not closed and remote:near(true) then
                if selected~=remote.rig.kind then choose(remote.rig.kind) end
                remote:command("panel")
            end
        end)
        local function touchButton(label,offset,key)
            local button=make("TextButton",gui,{Visible=false,Name=key,Text=label,
                Position=UDim2.new(1,-80,1,offset),Size=UDim2.fromOffset(56,48),
                TextColor3=ink,TextSize=24,Font=Enum.Font.GothamBold,
                BorderSizePixel=0,BackgroundColor3=rgb(46,45,73)})
            make("UICorner",button,{CornerRadius=UDim.new(0,14)})
            api:Connect(button.InputBegan,function(k)
                if motion and k.UserInputType==Enum.UserInputType.Touch then motion[key]=k end
            end)
            api:Connect(input.InputEnded,function(k)
                if motion and motion[key]==k then motion[key]=nil end
            end)
            return button
        end
        if input.TouchEnabled then
            climb=touchButton("↑",-260,"up")
            descend=touchButton("↓",-202,"down")
        end
    end
    local hudOK=pcall(cockpit)
    battle:bind(gui)
    api:AddCleanup(function()
        for _,tool in pairs(battle.tools) do tool:Destroy() end battle.tools={}
    end)
    local function hud()
        if not hudOK or not prompt then return end
        if remote.flight or remote.open or battle.dead or battle.control or battle.ride or battle.station or battle.build or (battle.context and battle.context.Visible) then
            prompt.Visible=false
            remotePrompt.Visible=false
            return
        end
        local rig=active or nearby()
        prompt.Visible=rig~=nil
        remotePrompt.Visible=remote:near("check")
        remotePrompt.Position=UDim2.new(.5,0,1,rig and -120 or -78)
        if not rig then return end
        local m=motion
        local title
        instruments.Visible=m~=nil
        if not active then title=tr("Сесть","Enter").."   ·   "..names[rig.kind]
        elseif m.landing then title=tr("Отменить посадку","Cancel landing")
        elseif m.air then title=tr("Выпрыгнуть","Bail out")
        else title=tr("Выйти","Exit").."   ·   "..names[rig.kind] end
        prompt.Text=(input.KeyboardEnabled and "[ E ]    " or "")..title
        if m and not m.flight then
            local speed=math.floor(abs(m.speed)*1.008+.5)
            local gear=m.speed<-.8 and "R" or (m.speed>.8 and "D" or "P")
            instruments.Text=string.format("%s    /    %03d %s    •    %s",gear,speed,tr("км/ч","km/h"),
                m.skid and tr("ДРИФТ","DRIFT") or m.brake>0 and tr("ТОРМОЗ","BRAKE") or (headlights and tr("ФАРЫ","LIGHTS") or "—"))
        end
        if m and m.flight then
            local alt=m.alt and tostring(math.floor(math.max(0,m.alt)*.28+.5)) or "—"
            instruments.Text=string.format("%d %s     •     %s %s\n%s",math.floor(m.speed*1.008+.5),
                tr("км/ч","km/h"),alt,tr("м","m"),m.landing and tr("Автопосадка","Auto landing")
                or (input.KeyboardEnabled and tr("WASD    •    Пробел ↑    Ctrl ↓","WASD    •    Space ↑    Ctrl ↓")
                or tr("Джойстик    •    ↑   ↓","Stick    •    ↑   ↓")))
        end
    end
    audio:prepare(selected)
    buttons()
    api:Connect(user.CharacterRemoving,function()
        battle:reset(false)
        remote:stopUsing()
        scene:closeChute()
        local rig=active
        stopMotion()
        if rig and not rig.hit then parkModel(rig) end
        undress()
        buttons()
    end)
    local clock=0
    local function render(dt)
        if closed then return end
        if active then
            local ok,err=pcall(update,dt)
            if not ok then fail(err) end
        end
        if remote.rig then
            local ok,err=pcall(remote.tick,remote,dt)
            if not ok then
                remote:clear()
                buttons()
                api:Notify(tr("Полёт завершён. ","Flight ended. ")..tostring(err):sub(1,140),"error")
            end
        end
        local ok,err=pcall(scene.step,scene,dt)
        if not ok then
            scene:reset()
            api:Notify(tr("Ошибка эффектов. ","Effect error. ")..tostring(err):sub(1,110),"warning")
        end
        local valid,why=pcall(battle.step,battle,math.min(dt,.1))
        if not valid then
            battle:reset(true)
            api:Notify(tr("Ошибка снаряжения. ","Equipment error. ")..tostring(why):sub(1,110),"warning")
        end
        if battle.control and battle.control.slot=="bird" then
            undress()
            if battle.third then release() else mask(user.Character) end
            battle.pilotHidden=true
        elseif battle.pilotHidden then
            release()
            battle.pilotHidden=nil
        end
        if uniform and not active and not battle.dead and not (battle.control and battle.control.slot=="bird") then
            local ok,err=pcall(dress)
            if not ok then
                uniform=false
                undress()
                release()
                buttons()
                api:Notify(tr("Форма отключена. ","Uniform disabled. ")..tostring(err):sub(1,140),"warning")
            end
        end
        if net then
            local running=pcall(net.step,net,dt)
            if not running then
                pcall(net.shutdown,net)
                net=nil
                syncCaption()
                netLabel.Text=tr("Локально   ·   ошибка связи","Local   ·   connection error")
            end
        end
        if not audio.closed then
            local ok=pcall(audio.step,audio,dt,motion,remote.flight)
            if not ok then audio:destroy() end
        end
        clock=clock+dt
        if clock>=.11 then
            clock=0
            if hudOK then hudOK=pcall(hud) end
        end
    end
    if run.BindToRenderStep then
        local binding="Garage73_"..tostring(battle.life)
        run:BindToRenderStep(binding,Enum.RenderPriority.Camera.Value+2,render)
        api:AddCleanup(function() run:UnbindFromRenderStep(binding) end)
    else api:Connect(run.RenderStepped,render) end

    local loading=false
    local retry
    local meter=api:CreateLabel("",{Id="tck_download"})
    meter.Size=UDim2.new(1,0,0,48)
    meter.TextColor3=api.Colors.AccentLight or ink
    local track=make("Frame",meter,{Position=UDim2.new(0,0,1,-5),
        Size=UDim2.new(1,0,0,5),BorderSizePixel=0,BackgroundColor3=rgb(54,63,83)})
    make("UICorner",track,{CornerRadius=UDim.new(0,3)})
    local fill=make("Frame",track,{Size=UDim2.fromScale(0,1),BorderSizePixel=0,
        BackgroundColor3=api.Colors.Accent})
    make("UICorner",fill,{CornerRadius=UDim.new(0,3)})
    local pulse=false
    local function progress(text,fraction,color)
        if closed then return end
        pulse=fraction==nil
        meter.Text=text
        meter.TextColor3=color or api.Colors.AccentLight or ink
        fill.BackgroundColor3=color or api.Colors.Accent
        fill.Position=UDim2.fromScale(0,0)
        fill.Size=UDim2.fromScale(clamp(fraction or .24,0,1),1)
    end
    api:Connect(run.RenderStepped,function()
        if pulse and loading and not closed then
            fill.Position=UDim2.fromScale(.38*(1+math.sin(os.clock()*4)),0)
        end
    end)
    local function transfer(stage,done,total)
        if closed then return false end
        if stage=="check" then
            progress(tr("Проверяю локальную копию…","Checking local copy…"))
        elseif stage=="repair" then
            progress(tr("Кэш повреждён. Скачиваю заново…","Bad cache. Downloading again…"),0)
            task.wait()
        elseif stage=="fetch" or stage=="single" then
            if done>0 then
                local totalText=string.format("%.1f",total/1024)
                if not en then totalText=totalText:gsub("%.",",") end
                progress(string.format("GitHub  ·  %d%%  ·  %d / %s %s",
                    math.floor(100*done/total),math.floor(done/1024),totalText,tr("КиБ","KiB")),done/total)
            else
                local msg=tr("Скачиваю с GitHub  ·  816,2 КиБ","Downloading from GitHub  ·  816.2 KiB")
                progress(msg)
                if stage=="fetch" then api:Notify(msg,"info") end
            end
        elseif stage=="verify" then
            progress(tr("Проверяю скачанный GLB…","Verifying downloaded GLB…"),math.min(1,done/total))
        elseif stage=="disk" then
            progress(tr("Файл прочитан с диска","Read from disk"),1)
        elseif stage=="write" then
            progress(tr("Сохраняю и проверяю копию…","Saving and checking local copy…"),1)
        end
        return not closed
    end

    local function finishLoad()
        if not api.Assets or type(api.Assets.LoadTCKModel)~="function" then return "core" end
        local bytes,source=api.Assets:LoadTCKModel(transfer)
        if closed then return "cancel" end
        if not bytes then return source end
        progress(tr("Собираю модель…","Building model…"),1)
        task.wait()
        if closed then return "cancel" end
        geometry=decode(bytes)
        bytes=nil
        if selected==1 and viewport then
            local ok=pcall(refreshDisplay)
            if not ok then
                viewport.Visible=false
                viewport,cam=nil,nil
                api:Notify(tr("Предпросмотр недоступен. Кнопки работают.",
                    "Preview unavailable. Controls are still active."),"warning")
            end
        end
        return source
    end

    local results={
        disk=tr("Готово  ·  Загружено с диска","Ready  ·  Loaded from disk"),
        saved=tr("Готово  ·  Скачано и сохранено на диск","Ready  ·  Downloaded and saved"),
        memory=tr("Готово в памяти. Нет доступа к файлам.","In memory only. File access unavailable."),
        write_error=tr("Готово в памяти. Копия на диске не подтверждена.",
            "In memory only. Could not verify disk copy."),
        network=tr("GitHub недоступен. Проверь подключение.","GitHub unavailable. Check your connection."),
        invalid=tr("Файл повреждён или версия GLB изменилась.","Corrupt or different GLB version."),
        core=tr("Нужна версия AXAHUB с загрузчиком TCK.","This requires AXAHUB with the TCK loader."),
        decode=tr("Ошибка чтения модели GLB.","Could not read the GLB model.")
    }

    local retryButton
    retry=function()
        if loading or closed or geometry then return end
        loading=true
        retryButton.Visible=false
        progress(tr("Проверяю локальную копию…","Checking local copy…"))
        api:Spawn(function()
            task.wait()
            if closed then return end
            local ok,how=pcall(finishLoad)
            if closed then return end
            loading=false
            if not ok then how="decode" geometry=nil end
            if not geometry then
                local reason=results[how] or results.decode
                progress(tr("Встроенный бусик  ·  ","Built-in van  ·  ")..reason,0,rgb(255,193,85))
                retryButton.Visible=how~="core"
                return
            end
            local stored=how=="disk" or how=="saved"
            progress(results[how] or results.memory,1,stored and rgb(83,212,162) or rgb(255,193,85))
            if slots[1] then rebuild(1) end
        end)
    end
    retryButton=api:CreateButton(tr("Повторить загрузку GLB","Retry GLB download"),function()
        audio:one("click")
        retry()
    end,
        {Id="tck_retry",Size=UDim2.new(1,0,0,36)})
    retry()
end

return {Init=init}
