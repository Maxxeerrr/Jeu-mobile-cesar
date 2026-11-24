extends GutTest
## L'horloge du décor (retour de testeur du 2026-11-24) : elle avance avec les images, et s'arrête en pause.

var _secondes_avant: float
var _fige_avant: bool


func before_each() -> void:
	_secondes_avant = HorlogeDuDecor.secondes
	_fige_avant = HorlogeDuDecor.fige


func after_each() -> void:
	HorlogeDuDecor.secondes = _secondes_avant
	HorlogeDuDecor.fige = _fige_avant


func test_le_decor_avance_quand_le_jeu_tourne() -> void:
	HorlogeDuDecor.fige = false
	HorlogeDuDecor.secondes = 10.0
	HorlogeDuDecor.avancer(0.5)
	assert_almost_eq(HorlogeDuDecor.secondes, 10.5, 0.0001)
	assert_almost_eq(HorlogeDuDecor.pas(0.25), 0.25, 0.0001)


func test_le_decor_s_arrete_en_pause() -> void:
	HorlogeDuDecor.fige = true
	HorlogeDuDecor.secondes = 10.0
	HorlogeDuDecor.avancer(0.5)
	assert_almost_eq(HorlogeDuDecor.secondes, 10.0, 0.0001, "en pause, le décor ne bouge pas")
	assert_almost_eq(HorlogeDuDecor.pas(0.25), 0.0, 0.0001)


func test_il_repart_d_ou_il_s_etait_arrete() -> void:
	HorlogeDuDecor.fige = true
	HorlogeDuDecor.secondes = 3.0
	HorlogeDuDecor.avancer(5.0)
	HorlogeDuDecor.fige = false
	HorlogeDuDecor.avancer(1.0)
	assert_almost_eq(HorlogeDuDecor.secondes, 4.0, 0.0001, "pas de saut à la reprise")
