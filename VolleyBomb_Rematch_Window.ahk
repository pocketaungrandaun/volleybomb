#Requires AutoHotkey v2.0
#SingleInstance Force
Persistent

; VolleyBomb - Background Rematch Bridge v1.0
; Exige AutoHotkey v2 no Windows.
; No segundo Roblox ATIVO, aperte Ctrl+Alt+F8 para registrar a janela.
; Ctrl+Alt+F9 liga/desliga o bridge. Ele NAO traz a janela para frente.
; O script Lua da segunda conta envia apenas a posicao de Rematch.
; O Roblox pode ignorar ControlClick em segundo plano.

SetControlDelay(-1)
global VB_Target := 0
global VB_Enabled := true
global VB_LastCommand := ""

OnClipboardChange(VB_OnClipboard)

^!F8:: {
    global VB_Target, VB_LastCommand
    try {
        processName := StrLower(WinGetProcessName("A"))
        if (processName != "robloxplayerbeta.exe") {
            VB_Flash("Ative a JANELA do segundo Roblox e aperte Ctrl+Alt+F8.")
            return
        }
        VB_Target := WinGetID("A")
        VB_LastCommand := ""
        VB_Flash("Segunda conta registrada. Pode voltar para a primeira.")
    } catch {
        VB_Flash("Nao consegui identificar a janela. Tente novamente.")
    }
}

^!F9:: {
    global VB_Enabled
    VB_Enabled := !VB_Enabled
    VB_Flash(VB_Enabled ? "Rematch externo: ON" : "Rematch externo: OFF")
}

VB_OnClipboard(kind) {
    global VB_Target, VB_Enabled, VB_LastCommand
    if (kind != 1 || !VB_Enabled || !VB_Target)
        return

    command := A_Clipboard
    if (command == VB_LastCommand)
        return

    if !RegExMatch(command, "^VBREMATCH\|([0-9]{1,5})\|([0-9]{1,5})\|([0-9]+(\.[0-9]+)?)$", &found)
        return

    VB_LastCommand := command
    if !WinExist("ahk_id " . VB_Target) {
        VB_Target := 0
        VB_Flash("A janela da segunda conta foi fechada. Registre novamente.")
        return
    }

    x := found[1] + 0
    y := found[2] + 0
    try {
        ; Envia o clique ao cliente escolhido sem ativar sua janela.
        ControlClick("x" . x . " y" . y,
            "ahk_id " . VB_Target, "", "Left", 1, "NA Pos")
        ; Nao confundir: a chamada pode retornar sem que o jogo aceite.
    } catch as error {
        VB_Flash("ControlClick falhou: " . error.Message)
    }
}

VB_Flash(message) {
    ToolTip(message)
    SetTimer(VB_HideTip, -2400)
}

VB_HideTip() {
    ToolTip()
}
