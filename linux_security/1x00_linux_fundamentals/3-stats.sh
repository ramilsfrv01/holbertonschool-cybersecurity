#!/bin/bash
ls -l $1 | awk -F ' ' '{print $3}' | uniq -c | sort -nr | head -1
