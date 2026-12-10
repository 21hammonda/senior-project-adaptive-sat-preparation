# Learning Beyond the Test Interface
### Designing and Evaluating Adaptive SAT Practice in Roblox

**Adalen Hammond**  
Yale University | Computing & the Arts  
CPSC 4900 Senior Thesis | Fall 2026  
Advisor: Professor Holly Rushmeier

[Play the Roblox Experience](https://www.roblox.com/games/130987289964830/SP-P1)

---

## Overview

This project explores how personalized SAT preparation can be integrated into a persistent, game-based learning environment while preserving the cognitive demands of conventional academic assessment.

Developed in Roblox Studio using Luau, the prototype integrates computational learner modeling, individualized question selection, instructional feedback, and persistent academic progress with an interactive three-dimensional learning environment.

The project brings together computer science, educational technology, game design, and visual design to investigate alternative approaches to academic preparation.

## Core Features

- **Adaptive practice:** The prototype included individualized question selection across 30 skills and eight SAT content domains.
- **Learner modeling:** Three complementary computational models for interpreting academic performance.
- **Instructional scaffolding:** Progressive hints, reasoning-based feedback, and interactive mathematical tools.
- **Learning Atlas:** Interactive curriculum navigation and skill-level mastery visualizations.
- **Independent assessment:** Conventional assessment activities that distinguish independent performance from supported practice.
- **Personalized worksheets:** Printable practice materials informed by individual learning histories.
- **Persistent learner profiles:** Academic progress, response histories, and recommendations maintained across sessions.
- **Game-based environment:** Customizable study rooms, exploration, and an academic reward system.

## Adaptive Learning Models

The adaptive learning system combines three complementary approaches to interpreting learner performance:

| Model | Function |
| --- | --- |
| Beta-Bernoulli Estimation | Represents cumulative performance and uncertainty. |
| Bayesian Knowledge Tracing (BKT) | Estimates the probability of underlying skill knowledge. |
| Exponentially Weighted Recency | Captures recent performance patterns and changes over time. |

A rule-based selection policy integrates these estimates with evidence coverage and overdue review requirements to generate interpretable practice recommendations.

Independent and instructionally supported responses are distinguished to preserve the interpretability of performance evidence.

## System Architecture


```mermaid
flowchart TD
    subgraph Client["Client — Roblox Player"]
        A[Practice Interface]
        H[Instructional Feedback]
        I[Mastery and Progress Visualization]
    end

    subgraph Server["Server — Adaptive Learning System"]
        B[Request Handling]
        C[Adaptive Item Selection]
        D[(Question Bank)]
        E[Response Validation and Scoring]
        F[Learner Model Updates]
        G[Persistent Learner Profile]
    end

    A -->|Request practice| B
    B --> C
    D --> C
    G --> C
    C -->|Selected question| A
    A -->|Submit response| E
    E --> H
    E --> F
    F --> G
    G --> I
```


The system uses a modular client-server architecture. Question selection, response validation, scoring, and learner profile management are handled server-side, while client-side modules support instructional interaction and progress visualization.

## Repository Structure

The source code is organized according to the Roblox Studio service hierarchy.

| Directory | Responsibility |
| --- | --- |
| [ReplicatedStorage](./ReplicatedStorage) | Shared computational models, skill taxonomy, mathematical utilities, and configuration modules. |
| [ServerScriptService](./ServerScriptService) | Adaptive selection, scoring, assessment, persistence, instructional feedback, and system tests. |
| [StarterPlayer](./StarterPlayer) | Client-side interfaces, progress visualizations, interactive notebooks, and game interactions. |


## Research and Evaluation

The prototype was evaluated through controlled computational experiments, persistent interaction records, and moderated contextual inquiries.

The evaluation examined:

- Learner model behavior under different response histories.
- Sensitivity to response order and recent performance.
- Adaptive selection under evidence coverage and review constraints.
- Persistence of learner state across sessions.
- Usability and interpretation of personalized recommendations.
- Interaction between educational functionality and game-based design.

The findings demonstrate the computational feasibility of integrating interpretable adaptive instruction within a persistent game environment. Further comparative evaluation is required to establish educational effectiveness and learning transfer.


## Source Code and Scope

This repository documents the computational implementation of the Fall 2026 senior thesis prototype.

It contains exported Luau scripts and modules organized according to the Roblox Studio service hierarchy. Three-dimensional models, environment geometry, graphical assets, and other Studio-specific instances are not included.

As a result, this repository is intended as a source-code reference rather than a standalone, executable Roblox project. The deployed experience can be accessed through the Roblox link above.

## Academic Information

**Project:** Learning Beyond the Test Interface: Designing and Evaluating Adaptive SAT Practice in Roblox

**Author:** Adalen Hammond  
**Institution:** Yale University  
**Program:** Computing & the Arts  
**Course:** CPSC 4900  
**Advisor:** Professor Holly Rushmeier  
**Completed:** December 2026

---

Developed as an independent undergraduate senior thesis project. This project is not an official College Board or Roblox Corporation educational product.
