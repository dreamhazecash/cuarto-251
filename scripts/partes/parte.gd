class_name Parte
extends Node3D
## Un pedazo de la partida. Lo suyo lo guarda aqui; lo que es de todos esta en principal.gd (juego).

var juego: Juego
var casa: Casa:
	get: return juego.casa
var jugador: Jugador:
	get: return juego.jugador
var controles: Controles:
	get: return juego.controles
