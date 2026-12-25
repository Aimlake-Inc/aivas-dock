!ifndef MUELLE_PRIVACY_PAGE_INCLUDED
!define MUELLE_PRIVACY_PAGE_INCLUDED
!include nsDialogs.nsh

Var AivasDockPrivacyCheckbox

LangString AivasDockPrivacyTitle 1033 "Privacy"
LangString AivasDockPrivacyTitle 1034 "Privacidad"
LangString AivasDockPrivacyTitle 1036 "Confidentialité"
LangString AivasDockPrivacySubtitle 1033 "Optional connections and your preferences"
LangString AivasDockPrivacySubtitle 1034 "Conexiones opcionales y tus preferencias"
LangString AivasDockPrivacySubtitle 1036 "Connexions facultatives et préférences"
LangString AivasDockPrivacyBody 1033 "AIVAS Dock has no analytics or telemetry. Updates are manual. AI usage reads client credentials locally and authenticates only with its provider.$\r$\n$\r$\nWeather is enabled by default and needs a city or Windows location permission. Approximate coordinates go to Open-Meteo, or MET Norway as a backup; city lookup may use BigDataCloud. Selected wallpapers download from GitHub. These services see your IP.$\r$\n$\r$\nPreferences and caches stay on your PC. Optional connections can be disabled in Settings. Updates preserve existing choices."
LangString AivasDockPrivacyBody 1034 "AIVAS Dock no tiene analítica ni telemetría. Las actualizaciones son manuales. El uso de IA lee credenciales locales y se autentica solo con su proveedor.$\r$\n$\r$\nEl clima está activo por defecto y necesita una ciudad o permiso de ubicación de Windows. Envía coordenadas aproximadas a Open-Meteo, o MET Norway como respaldo; buscar la ciudad puede usar BigDataCloud. Los fondos elegidos se descargan de GitHub. Estos servicios reciben tu IP.$\r$\n$\r$\nAjustes y cachés quedan en tu PC. Puedes desactivar estas conexiones en Ajustes. Las actualizaciones conservan tus preferencias."
LangString AivasDockPrivacyBody 1036 "AIVAS Dock n'a ni analyse ni télémétrie. Les mises à jour sont manuelles. L'usage IA lit les identifiants locaux et s'authentifie uniquement auprès du fournisseur concerné.$\r$\n$\r$\nLa météo est activée par défaut et nécessite une ville ou l'autorisation de localisation Windows. Les coordonnées approximatives vont à Open-Meteo, ou MET Norway en secours ; la ville peut être recherchée via BigDataCloud. Les fonds choisis viennent de GitHub. Ces services voient votre IP.$\r$\n$\r$\nRéglages et caches restent sur votre PC. Ces connexions se désactivent dans Paramètres. Les choix existants sont conservés."
LangString AivasDockPrivacyLink 1033 "Full privacy policy and service policies"
LangString AivasDockPrivacyLink 1034 "Política completa y políticas de los servicios"
LangString AivasDockPrivacyLink 1036 "Politique complète et politiques des services"
LangString AivasDockPrivacyOfflineLabel 1033 "Disable update checks, AI usage and weather on first launch"
LangString AivasDockPrivacyOfflineLabel 1034 "Desactivar consultas de actualizaciones, uso de IA y clima al iniciar"
LangString AivasDockPrivacyOfflineLabel 1036 "Désactiver les recherches de mises à jour, l'usage IA et la météo au démarrage"
LangString AivasDockPrivacyExisting 1033 "An existing configuration was found. Change these choices in Settings."
LangString AivasDockPrivacyExisting 1034 "Ya existe una configuración. Cambia estas opciones desde Ajustes."
LangString AivasDockPrivacyExisting 1036 "Une configuration existe déjà. Modifiez ces choix dans Paramètres."

Function AivasDockPrivacyPage
  IfSilent 0 +2
    Abort
  ${If} $PassiveMode = 1
  ${OrIf} $UpdateMode = 1
    Abort
  ${EndIf}
  !insertmacro MUI_HEADER_TEXT "$(AivasDockPrivacyTitle)" "$(AivasDockPrivacySubtitle)"
  nsDialogs::Create 1018
  Pop $R0
  ${If} $R0 == error
    Abort
  ${EndIf}
  ${NSD_CreateLabel} 0 0 100% 58% "$(AivasDockPrivacyBody)"
  Pop $R0
  ${NSD_CreateLink} 0 62% 100% 8% "$(AivasDockPrivacyLink)"
  Pop $R0
  ${NSD_OnClick} $R0 AivasDockOpenPrivacyPolicy
  ${NSD_CreateCheckbox} 0 74% 100% 12% "$(AivasDockPrivacyOfflineLabel)"
  Pop $AivasDockPrivacyCheckbox
  ${If} ${FileExists} "$APPDATA\AIVAS Dock\config.json"
    EnableWindow $AivasDockPrivacyCheckbox 0
    ${NSD_CreateLabel} 0 87% 100% 12% "$(AivasDockPrivacyExisting)"
    Pop $R0
  ${ElseIf} $AivasDockPrivacyOffline = 1
    ${NSD_SetState} $AivasDockPrivacyCheckbox ${BST_CHECKED}
  ${EndIf}
  nsDialogs::Show
FunctionEnd

Function AivasDockPrivacyLeave
  ${NSD_GetState} $AivasDockPrivacyCheckbox $AivasDockPrivacyOffline
FunctionEnd

Function AivasDockOpenPrivacyPolicy
  Pop $R0
  ExecShell "open" "https://app.aimlake.com/free-tools/aivas-dock#privacy"
FunctionEnd
!endif
