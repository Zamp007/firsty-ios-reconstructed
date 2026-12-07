# Firsty iOS — Reconstrução Completa via REA (`com.firsty.app`)

Projeto **Flutter + Swift nativo** reconstruído a partir da análise estática com **REA (Reverse Engineer Anything)** do pacote `Firsty.ipa` (SHA-256 `835ba768796635d0c811f5273fab9aebea7fdf3a31f08948a5b1c7417a8ed431`, pacote interno `bamboo_connected`).

## Evidências REA (Proveniência)
- **Inventário IPA**: `ev_35a73b4bdfda777bed54a4cc98e1aad048639543d3b8dc7c2653b82ab0d0137c` (1.419 arquivos, 0 contradições)
- **Apple Application Graph**: `Payload/Runner.app` (Flutter + `esim_connect.framework` + `WebRTC` + `Adyen` + `live_activities` + `FirstyNotificationExtension.appex`)
- **Binary Hardening (`Runner`, `App`, `esim_connect`)**: `ev_73ac19d1...`, `ev_c87ed940...`, `ev_3e274a91...` (`cryptid=0`, arm64)
- **Bundle completo exportado**: `rea_evidence_bundle.json`

## Módulos Reconstruídos
1. **Onboarding & Login** (`lib/features/onboarding/onboarding_page.dart`): boas-vindas com logo oficial, checagem nativa de hardware eSIM (`DeviceChecker`), guia de ativação de roaming e login (Email / Apple / Google).
2. **Início / Conexão Global** (`lib/features/home/home_page.dart`): seletor de país (160+ países / parceiros 5G/LTE), medidor circular e cronômetro ao vivo (**Firsty Free**, **Comfort+**, **First Class**, **Mensal**), recompensa por anúncio (+60 min + Firsty Coins), pausa/retomada, Live Activity e card de parceiros.
3. **Planos & Pacotes** (`lib/features/plans/plans_page.dart`): calculadora por dias, planos **Firsty Free**, **Comfort+ (€1/dia)**, **First Class (€2/dia + Hotspot)**, **Mensal 15 GB / 100 GB / World** e checkout estilo Apple Pay / Adyen.
4. **Chamadas Internacionais VoIP** (`lib/features/calling/calling_page.dart`): discador E.164, contatos, histórico, saldo de créditos com recarga e tela de chamada ativa (`sip.firsty.app`).
5. **Suporte & Diagnóstico de Rede** (`lib/features/support/support_page.dart`): ping real para `https://firsty.network/ping` com latência em ms, atalho para Ajustes Celular iOS, guia visual com as 5 telas oficiais (`assets/troubleshooting/screens/1..5.png`) e FAQ.
6. **Perfil & Gerenciador eSIM** (`lib/features/profile/profile_page.dart`): detalhes ICCID/EID/SM-DP+/MCC-MNC (`206-01`), instalação 1-toque via `EsimConnectPlugin.swift` (`CTCellularPlanProvisioning` + Universal Link `https://esimsetup.apple.com/esim_qrcode_provisioning?carddata=`), código LPA copiável, convite de amigos (`1firsty.onelink.me`), tema claro/escuro e todos os **12 idiomas oficiais do Firsty**.
7. **GitHub Actions macOS Unsigned IPA** (`.github/workflows/ios-unsigned-release.yml`): workflow pronto para gerar a `.ipa` sem assinatura para GBox.
