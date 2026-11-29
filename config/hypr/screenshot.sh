#!/bin/bash
pkill -x flameshot
sleep 0.5
flameshot gui -p ~/Pictures/Screenshots/ -c
