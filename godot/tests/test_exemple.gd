extends GutTest
## Test d'exemple : prouve que GUT se lance en ligne de commande.


func test_addition() -> void:
	assert_eq(1 + 1, 2, "1 + 1 doit valoir 2")


func test_division_entiere() -> void:
	# Piège connu (MIGRATION_GODOT.md §6) : 5 / 2 vaut 2 entre entiers.
	assert_eq(5 / 2, 2)
	assert_eq(5 / 2.0, 2.5)
