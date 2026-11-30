#!/bin/bash
sleep 0.5

if hyprctl monitors | grep -q "DELL U2724DE"; then
    # Home (daisy chain Dell)
    # 27" Dell U2724DE
    hyprctl dispatch 'hl.dsp.workspace.move({workspace="1", monitor="desc:Dell Inc. DELL U2724DE 7CNSLJ4"})'
    hyprctl dispatch 'hl.dsp.workspace.move({workspace="2", monitor="desc:Dell Inc. DELL U2724DE 7CNSLJ4"})'
    hyprctl dispatch 'hl.dsp.workspace.move({workspace="3", monitor="desc:Dell Inc. DELL U2724DE 7CNSLJ4"})'
    hyprctl dispatch 'hl.dsp.workspace.move({workspace="4", monitor="desc:Dell Inc. DELL U2724DE 7CNSLJ4"})'
    hyprctl dispatch 'hl.dsp.workspace.move({workspace="5", monitor="desc:Dell Inc. DELL U2724DE 7CNSLJ4"})'

    # 24" Dell U2414H
    hyprctl dispatch 'hl.dsp.workspace.move({workspace="6", monitor="desc:Dell Inc. DELL U2414H 292K46AP0M0L"})'
    hyprctl dispatch 'hl.dsp.workspace.move({workspace="7", monitor="desc:Dell Inc. DELL U2414H 292K46AP0M0L"})'
    hyprctl dispatch 'hl.dsp.workspace.move({workspace="8", monitor="desc:Dell Inc. DELL U2414H 292K46AP0M0L"})'
    hyprctl dispatch 'hl.dsp.workspace.move({workspace="9", monitor="desc:Dell Inc. DELL U2414H 292K46AP0M0L"})'
    hyprctl dispatch 'hl.dsp.workspace.move({workspace="10", monitor="desc:Dell Inc. DELL U2414H 292K46AP0M0L"})'
else
    # Elsewhere (ex. office : screen plug with HDMI + PC)
    hyprctl dispatch 'hl.dsp.workspace.move({workspace="1", monitor="HDMI-A-1"})'
    hyprctl dispatch 'hl.dsp.workspace.move({workspace="2", monitor="HDMI-A-1"})'
    hyprctl dispatch 'hl.dsp.workspace.move({workspace="3", monitor="HDMI-A-1"})'
    hyprctl dispatch 'hl.dsp.workspace.move({workspace="4", monitor="HDMI-A-1"})'
    hyprctl dispatch 'hl.dsp.workspace.move({workspace="5", monitor="HDMI-A-1"})'

    hyprctl dispatch 'hl.dsp.workspace.move({workspace="6", monitor="eDP-1"})'
    hyprctl dispatch 'hl.dsp.workspace.move({workspace="7", monitor="eDP-1"})'
    hyprctl dispatch 'hl.dsp.workspace.move({workspace="8", monitor="eDP-1"})'
    hyprctl dispatch 'hl.dsp.workspace.move({workspace="9", monitor="eDP-1"})'
    hyprctl dispatch 'hl.dsp.workspace.move({workspace="10", monitor="eDP-1"})'
fi
