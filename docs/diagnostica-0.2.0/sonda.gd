extends SceneTree

# Diagnostica osservativa: copiare come tests/sonda_test.gd SOLO nel progetto temporaneo.
func _initialize() -> void:
	if not preload("res://tests/test_sandbox.gd").is_isolated():
		quit(2)
		return
	var probes := {
		"INF-07": "PAUSA\nPAUSA\nAVANTI 3",
		"P1-01": "AVANTI 4",
		"P3-03": "AVANTI 6",
		"P3-06": "AVANTI 1\nDESTRA\nDESTRA\nAVANTI 1",
		"P5-05": "AVANTI 1",
		"S1-01": "VAI A (2,0)\nATTIVA\nVAI A (4,0)\nATTIVA\nVAI A (6,0)\nATTIVA",
		"S1-05": "IMPOSTA a1 = 6\nIMPOSTA a2 = 20\nIMPOSTA a3 = 12",
		"S2-02": "IMPOSTA media = 10",
		"S3-08": "IMPOSTA test_superati = 8",
		"S3-09": "IMPOSTA ciclo_presente = FALSO"
	}
	for id in probes:
		var m := MissionRepository.mission(id)
		var sim = preload("res://scripts/core/simulator.gd").new()
		sim.setup(m)
		var r: Dictionary = sim.run(probes[id])
		print("SONDA ", id, " ", r.success, " ", r.failure_reason)
	quit()
