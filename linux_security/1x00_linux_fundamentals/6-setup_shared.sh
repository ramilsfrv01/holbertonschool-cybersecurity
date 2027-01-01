#!/bin/bash
mkdir -p "$1" 
chmod 3770 "$1"
chown root:"$2" "$1"
