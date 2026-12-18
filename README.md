# Gear City - Local AI Challenge

This repo contains a singlepage HTML app, rendered with local AI.

Inspiration: [Gear City Reddit](https://www.reddit.com/r/LocalLLaMA/comments/1yfl493/qwen435b_is_insane/)

## Technical specs

| Component | Spec |
|-----------|------|
| CPU | Ryzen 5 3600 |
| GPU | RX 9060 XT, 16 GB |
| RAM | 64 GB |

## Model specs

- Model: `TBD`
- Quantization: `TBD`
- Harness: pi v1.10.0
- Skills
  - `ponytail`: lazy senior dev mode, level: full
  - `gh-pr`: commit on a branch, push, open/update GitHub PR

## Prompts

Prompt 1

> This is a software development project using git. Make a photorealistic single-file contained html Three.js of Gear City. This city is entirely made of multiple layers of different sizes of gear. Interlocking between gears enables motion laterally and vertically. People and vehicles, nightlife, and shops are also key components of the city. It needs to have a day/night cycle. First, create SPEC.md that holds all your ideas - add to this file in incremental steps and commits. Second, using the design in SPEC.md, start developing in incremental steps and commits. Use the gh-pr skil to create a feature branch, commit, push, create pr, review, merge and check that the new release is there.

Prompt 2:

> Imagine 20 other features that would make gear city even more exciting. Put them in SPEC.md as a "New Features" section. Then, one by one, build each feature. Develop with incremental steps and commits. Use the gh-pr skil to create a feature branch, commit, push, create pr, review, merge and check that the new release is there.
