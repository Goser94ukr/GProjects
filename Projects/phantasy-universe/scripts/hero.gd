class_name Hero
extends RefCounted
## Характеристики героя та їх ріст.

var name := "Олівія"
var level := 1
var experience := 0
var max_hp := 30
var hp := 30
var max_tp := 10
var tp := 10
var attack := 8
var defence := 3


func exp_to_next() -> int:
	return level * 10


## Додає досвід. Повертає true, якщо рівень виріс.
func gain_exp(amount: int) -> bool:
	experience += amount
	var leveled := false
	while experience >= exp_to_next():
		experience -= exp_to_next()
		level += 1
		max_hp += 6
		max_tp += 2
		attack += 2
		defence += 1
		leveled = true
	if leveled:
		restore()
	return leveled


func restore() -> void:
	hp = max_hp
	tp = max_tp
