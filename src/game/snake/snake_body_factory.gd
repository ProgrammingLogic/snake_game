class_name SnakeBodyFactory
extends Node
## Creates SnakeBody nodes.

## variations of a SnakeBody node
enum BodyVariation {
	HEAD,
	DEFAULT,
}

## SnakeBody variations mapped to scene files
const SCENES: Dictionary[BodyVariation, PackedScene] = {
	BodyVariation.DEFAULT: preload("uid://b5wrepxg41yro"),
	BodyVariation.HEAD: preload("uid://bfmbjodnldoab"),
}


## creates a body part of the given variation
static func create(variation: BodyVariation = BodyVariation.DEFAULT) -> SnakeBody:
	return SCENES[variation].instantiate()
