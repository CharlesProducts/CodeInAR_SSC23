# Code in AR

> An augmented-reality playground where you drop 3D objects into your room and code their behavior in Swift, live.

## Context
Swift Student Challenge 2023 — solo project, first year of engineering school.
One of my very first mobile projects, on deliberately ambitious ground: a way to explore AR and the idea of creating *through* code.

## What it does
- Place 3D objects in an AR scene (plane detection)
- Edit each object's behavior in a built-in mini Swift IDE
- Run the code live: variables, description, info display, movement, and
  triggering the object's animations

```swift
var maker = "Apple.inc"
Plane.description = "..."
Plane.showInfo(title: "Color :", info: "Yellow & Green")
Plane.moveTo(x: ..., y: ..., z: ...)
Plane.playAnimation(animationNumber: 1)
```

## Stack
Swift · ARKit · SceneKit · custom command interpreter

## My role
Everything: design, AR/SceneKit integration, and the mini-interpreter that parses and executes the code typed on screen.

## Limitations
This is an experimental project. The interpreter only covers a small subset of
Swift — the goal was never to reimplement Swift, but to learn while having fun.

## Vision
The long-term idea: spawn an animated rocket, code a bit of gravity logic, and fire the right animations at the right moment to make it take off and land on the furniture in the room. I never got that far, but that was the direction.

## Demo

<!-- Screenshots -->
1 - Once the room is scanned, tap the "Add" button to place a 3D object of your choice into the environment.

![AR object placement](docs/screenshot-ar.png)

2 - The second screenshot shows the custom Swift IDE where you can play with the behavior of placed objects.

![Code editor](docs/screenshot-editor.png)
