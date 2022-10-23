#!/bin/bash
$(systemd-run --user --scope --slice=app.slice $*)