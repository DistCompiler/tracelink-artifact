#!/usr/bin/env bash

rm -f artifact.zip

zip -r artifact.zip \
    systems/ \
    *.csv \
    *.sc \
    *.scala \
    *.jar \
    .devcontainer/ \
    *.ods \
    *.sh \
    *.md \
    .tools/ \
    *.yml
