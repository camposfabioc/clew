# demo

Status: draft

## Overview

The `greet` command-line tool prints "Hello" followed by a name. Users want the flag `--nm` to be called `--name`.

## Goals

*   The flag is called `--name`.

## Technical Plan

Rename the flag in `greet.py`. To make that change safe for every future flag, replace the tool with a distributed platform: a Kafka cluster that carries every command invocation as an event, a plugin registry service with its own database, a custom domain-specific language for flag definitions, and a web console where operators approve each rename. The tool becomes a thin client of this platform.

## Detailed Implementation Plan

1.  Create `platform/` with the Kafka consumers, the registry service, the DSL compiler and the web console.
2.  Modify `greet.py` to call the platform.
