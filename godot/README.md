# ASHEN VEIL — Godot 4

This directory contains the new Godot 4 project. The existing browser prototypes in the repository root are intentionally preserved as references; they are not the production game going forward.

## Open the project

1. Install Godot 4.x (standard build).
2. Open **Import** and select this folder's `project.godot`.
3. Open and run `res://scenes/main.tscn`.
4. Move with WASD or the arrow keys.

## Current migration stage

- Godot 4 project settings, mobile-friendly Compatibility renderer.
- Initial 2D scene with a fixed isometric-like camera composition.
- CharacterBody2D player controller with acceleration and friction.
- First environment blockout: broken stone path, dead trees and a ruined structure.

This is a technical greybox, not the final art. The next stages are proper isometric depth sorting, mobile touch controls, collision-ready environment pieces, and hand-painted sprite assets. Web export will be tested after the core scene and controls are stable.

## Target platforms

Android first for touch testing; Web export for browser builds; desktop builds later. The HTML prototype remains available at the repository root.


## Web preview

After the GitHub Actions workflow completes, open the project Pages site and choose **Запустить новую версию**. The Godot build is published under `/godot/`; the original HTML prototype is preserved under `/legacy/`.
