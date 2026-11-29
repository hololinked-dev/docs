---
title: Introduction
description: hololinked introduces SCADA & IoT systems to beginners
---

# hololinked - Pythonic Object-Oriented Supervisory Control & Data Acquisition / Internet of Things

`hololinked` is a beginner-friendly, extensible Pythonic tool suited for instrumentation control and data acquisition over a network (IoT & SCADA).

As a novice, you have a requirement to control and capture data from your hardware, say in your electronics or science lab, and show the data in a dashboard, provide a PyQt GUI or run automated scripts. `hololinked` can help. Even for isolated desktop applications or a small setup without networking, one can still separate the concerns of the tools that interact with the hardware & the hardware itself.

If you are a web developer or an industry professional looking for a web standards compatible, interoperable (high-speed) IoT runtime, `hololinked` can be a decent choice. By conforming to [W3C Web of Things](https://www.w3.org/WoT/), one can expect a consistent API and flexible bidirectional message flow to interact with your devices, irrespective of the underlying protocol. Currently HTTP, MQTT & ZMQ are supported.


<div align="left">

<a href="https://github.com/hololinked-dev/docs">
    <img src="https://img.shields.io/github/actions/workflow/status/hololinked-dev/docs/ci.yaml?label=Build%20And%20Publish%20Docs" alt="Documentation Status">
</a>
<a href="https://github.com/hololinked-dev/hololinked/actions/workflows/ci-pipeline-native-repo.yml">
    <img src="https://img.shields.io/github/actions/workflow/status/hololinked-dev/hololinked/ci-pipeline-native-repo.yml?branch=main&label=CI%20Pipeline" alt="CI Pipeline Status">
</a>
<img src="https://img.shields.io/badge/linter-ruff-blue?logo=ruff&logoColor=white" alt="Ruff Linter">
<a href="https://pypi.org/project/hololinked/">
    <img src="https://img.shields.io/pypi/v/hololinked?label=pypi%20package" alt="PyPI">
</a>
<a href="https://anaconda.org/conda-forge/hololinked">
    <img src="https://anaconda.org/conda-forge/hololinked/badges/version.svg" alt="Anaconda">
</a>
<a href="https://codecov.io/github/hololinked-dev/hololinked">
    <img src="https://codecov.io/github/hololinked-dev/hololinked/graph/badge.svg?token=5DI4XJ2KX9" alt="codecov">
</a>
<a href="https://anaconda.org/conda-forge/hololinked">
    <img src="https://img.shields.io/conda/d/conda-forge/hololinked" alt="Conda Downloads">
</a>
<a href="https://pypistats.org/packages/hololinked">
    <img src="https://img.shields.io/pypi/dm/hololinked?label=pypi%20downloads" alt="PyPI - Downloads">
</a>
<a href="https://doi.org/10.5281/zenodo.12802841">
    <img src="https://zenodo.org/badge/DOI/10.5281/zenodo.15155942.svg" alt="DOI">
</a>
<a href="https://discord.com/invite/kEz87zqQXh">
    <img src="https://img.shields.io/discord/1265289049783140464?label=Discord%20Members&amp;logo=discord" alt="Discord">
</a>
<a href="mailto:info@hololinked.dev">
    <img src="https://img.shields.io/badge/email-brown" alt="email">
</a>
<a href="https://forms.gle/FB4XwkUDt1wV4GGPA">
    <img src="https://img.shields.io/badge/feedback%20form-brown" alt="feedback">
</a>

</div>

<img src="https://hololinked-project-website.s3.fr-par.scw.cloud/demo-v2.gif" alt="hololinked demo: a Thing controlled from a browser dashboard" width="2546" height="1366">

---

## High Level Overview

Each device, or **Thing**, is modeled in software with:

- **Properties**: Validated, get-set attributes for settings, captured/computed data, or network-accessible values.

    - _Oscilloscope_ - time resolution, time range, channel data
    - _Camera_ - frame rate, exposure time, captured image
    - _DC Power Supply_ - current, voltage, voltage range, max allowed current

- **Actions**: Methods that command the hardware to perform operations.

    - _Oscilloscope_ - connect/disconnect hardware
    - _Camera_ - snap image or start/stop video capture
    - _DC Power Supply_ - execute control routines (e.g., closed-loop control)

- **Events**: Asynchronous messages or data streams to clients (e.g., alarms, measured values)

    - _Oscilloscope_ - publishes captured waveforms once a measurement is complete
    - _Camera_ - streams images as events
    - _DC Power Supply_ - raises alarms on over-current or over-voltage

This separation is independent of:

- the network protocol used for communication (HTTP, MQTT, ZMQ etc.)
- data serialization or binary representation (JSON, MessagePack, Pickle etc.)
- security or access control mechanisms (JWT, Basic Auth, OAuth etc.)

The `Thing` object (as in OOP) represents the physical device and is modeled as a class, encapsulating its properties, actions, and events as its attributes & methods. 

Additionally, **state machines** can constrain property and action execution:

- _Oscilloscope_ - Cannot start a new measurement while one is ongoing
- _Camera_ - Cannot change exposure time while capturing video

---

## Benefits you get when you use hololinked

- technology independent and technology extensible architecture -> handles technology changes. 
- it's not a solution that uses "a different set of technologies to solve the same problem". It solves a problem irrespective of the underlying technologies. AI included. You choose the tech stack or extend it with your stack (PRs welcome for new tech adapters and new features).
- simple to understand and simplifies contradictory viewpoints
- scalable, performant, interoperable and can be used in different domains (IoT, microservices, networked control systems, web, RPCs etc.)
- metadata rich - use AI agents, API tools, whatever.
- security built in

---

<a id="ready-to-get-started"></a>

!!! tip "Ready to get started?"
    Please see:

    - [Handbook](handbook/servers) section for concepts
    - Code examples and the [Examples Repository](https://github.com/hololinked-dev/examples) section for hardware-specific implementations
    - Online (live) examples listed on the [project website](https://hololinked.dev)

    Office hours are available on request for any formal or informal discussions, help with implementation or just to say hi:

    - Every Wednesday 4-6PM CET/CEST
    - Every Friday 9-10AM CET/CEST, 4-5PM CET/CEST

    Please email <a href="mailto:info@hololinked.dev">info@hololinked.dev</a>. You can also ask questions in the [Discord group](https://discord.com/invite/kEz87zqQXh) (currently no participants).
