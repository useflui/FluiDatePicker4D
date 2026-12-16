<p align="center">
  <img src="assets/FLUI-logo.png" alt="FLUI DatePicker 4D Logo" width="280">
</p>

<h1 align="center">FluiDatePicker4D</h1>

<p align="center">
  <strong>Componente moderno de seleção de datas, intervalos e data/hora para Delphi VCL com renderização vetorial em GDI+, calendário flutuante interativo e personalização visual completa.</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Delphi-VCL-red.svg" alt="Delphi VCL">
  <img src="https://img.shields.io/badge/Render-GDI%2B%20Anti--Aliasing-blue.svg" alt="GDI+">
  <img src="https://img.shields.io/badge/Dependencies-Zero-brightgreen.svg" alt="Zero Dependencies">
  <img src="https://img.shields.io/badge/License-MIT-green.svg" alt="License">
  <img src="https://img.shields.io/badge/Platform-Windows-lightgrey.svg" alt="Windows">
</p>

---

## 🌟 Destaques e Recursos

- 📅 **Três Modos de Operação (`Mode`):**
  - `dpmSingle`: seleção simples de data única.
  - `dpmRange`: seleção de intervalo de datas em dois cliques (`Date` até `EndDate`) com faixa contínua suave (`RangeFillColor`), pré-visualização em tempo real no hover e formatação automática do intervalo.
  - `dpmDateTime`: seleção de data com controles integrados de **Hora e Minuto** (`+` / `-` e scroll do mouse) e botão **Aplicar**.
- 🪟 **Calendário Flutuante GDI+ (`TFluiDatePickerPopup`):**
  - Janela flutuante sem bordas (`WS_POPUP`, `WS_EX_TOPMOST`, `WS_EX_TOOLWINDOW`, `CS_DROPSHADOW`) com cantos arredondados via `SetWindowRgn` e posicionamento inteligente dentro da área útil do monitor (inverte para cima automaticamente quando próximo à borda inferior).
  - **Três visões interativas:** Grade de **Dias**, Grade de **Meses** e Grade de **Anos** (clique no cabeçalho de mês/ano para alternar rapidamente entre visões).
  - Ícones vetoriais desenhados em GDI+ (calendário, setas `<` / `>`, relógio, `+`/`-` e botão limpar `X`), sem dependência de imagens externas.
  - Cabeçalhos de dias da semana localizados conforme o sistema, suporte a início da semana no **Domingo** ou **Segunda-feira** (`FirstDayOfWeek`), destaque para **Hoje** (`TodayRingColor`), dias fora do mês suavizados e rodapé com botões **Hoje** e **Limpar**.
- 🎯 **Restrições e Validações:** Limites `MinDate` / `MaxDate`, bloqueio de finais de semana (`DisableWeekends`) e evento customizável `OnDateDisabled` para feriados ou regras de negócio específicas.
- 🏷️ **Rótulo Superior e Texto de Ajuda:** Suporte integrado a `LabelCaption` / `LabelFont` / `LabelSpacing` e `HelperText` / `EnabledHelperText` / `HelperTextFont` / `HelperTextAlignment`.
- ⌨️ **Navegação por Teclado e Valor Nulo:** Suporte completo a `TabStop`, `Espaço`/`Enter`/`Alt+Seta Abaixo` para abrir, `Esc` para fechar, `Delete`/`Backspace` para limpar e botão clicável `X` quando `AllowNull = True`.

---

## 📦 Instalação

1. Abra o Delphi IDE (compatível com **Delphi XE até Delphi 12 Athens**).
2. Abra o pacote `FluiDatePicker4D.dpk` localizado na raiz do repositório.
3. No painel **Project Manager**, clique com o botão direito em `FluiDatePicker4D.bpl`:
   - Selecione **Build** (ou `Shift + F9`).
   - Selecione **Install**.
4. O componente **`TFluiDatePicker`** será registrado na paleta de componentes sob a categoria **FLUI**.
5. Adicione a pasta `src` ao **Library Path** do Delphi:
   - Acesse **Tools > Options > Language > Delphi > Library**.
   - Em **Selected Platform** (`32-bit Windows` / `64-bit Windows`), inclua o caminho `...\FluiDatePicker4D\src`.

---

## 📋 Propriedades do Componente

### 📅 Comportamento, Valor e Restrições

| Propriedade | Tipo | Padrão | Descrição |
| :--- | :--- | :--- | :--- |
| `Mode` | `TFluiDatePickerMode` | `dpmSingle` | Modo de seleção: `dpmSingle`, `dpmRange` ou `dpmDateTime`. |
| `AllowNull` | `Boolean` | `True` | Permite estado vazio (`IsEmpty = True`) e exibe o botão de limpar (`X` e `Limpar`). |
| `IsEmpty` | `Boolean` | `True` | Indica se o componente está sem data selecionada. |
| `Date` | `TDateTime` | `0` | Data selecionada (ou data inicial em `dpmRange`, ou data+hora em `dpmDateTime`). |
| `EndDate` | `TDateTime` | `0` | Data final do intervalo no modo `dpmRange`. |
| `DateFormat` | `string` | `'dd/mm/yyyy'` | Máscara de exibição para os modos `dpmSingle` e `dpmRange`. |
| `DateTimeFormat` | `string` | `'dd/mm/yyyy hh:nn'` | Máscara de exibição para o modo `dpmDateTime`. |
| `RangeSeparator` | `string` | `' - '` | Separador exibido entre `Date` e `EndDate` no modo `dpmRange`. |
| `MinDate` | `TDateTime` | `0` | Data mínima permitida (`0` = sem limite inferior). |
| `MaxDate` | `TDateTime` | `0` | Data máxima permitida (`0` = sem limite superior). |
| `DisableWeekends` | `Boolean` | `False` | Desabilita sábados e domingos no calendário. |
| `FirstDayOfWeek` | `TFluiFirstDayOfWeek` | `fdwSunday` | Primeiro dia da semana na grade (`fdwSunday` ou `fdwMonday`). |
| `ReadOnly` | `Boolean` | `False` | Impede abertura do calendário e limpeza pelo usuário. |

---

### 🎨 Aparência do Campo (Trigger)

| Propriedade | Tipo | Padrão | Descrição |
| :--- | :--- | :--- | :--- |
| `Rounding` | `Integer` | `8` | Raio de arredondamento dos cantos da caixa de entrada em GDI+. |
| `BorderWidth` | `Single` | `1.0` | Espessura da borda em pixels. |
| `BorderColor` | `TColor` | `$00E7E4E4` | Cor da borda em repouso (Zinc-200). |
| `FocusedColor` | `TColor` | `$001B1818` | Cor da borda quando focado ou com o popup aberto (Zinc-900). |
| `HoverColor` | `TColor` | `$00FAFAFA` | Cor de fundo ao passar o mouse sobre o campo (Zinc-50). |
| `BackgroundColor` | `TColor` | `clWhite` | Cor de fundo padrão do campo. |
| `Placeholder` | `string` | `'Selecione uma data...'` | Texto exibido quando `IsEmpty = True`. |
| `PlaceholderColor` | `TColor` | `$007A7171` | Cor do texto de placeholder (Zinc-500). |
| `ShowIcon` | `Boolean` | `True` | Exibe ou oculta o ícone vetorial de calendário. |
| `IconPosition` | `TFluiCalendarIconPosition` | `cipLeft` | Posição do ícone de calendário (`cipLeft` ou `cipRight`). |
| `IconColor` | `TColor` | `$007A7171` | Cor do ícone vetorial de calendário. |

---

### 🏷️ Rótulo Superior e Texto de Ajuda

| Propriedade | Tipo | Padrão | Descrição |
| :--- | :--- | :--- | :--- |
| `LabelCaption` | `string` | `''` | Texto exibido acima do campo de entrada. |
| `LabelFont` | `TFont` | `Segoe UI, 9pt, Bold` | Fonte personalizada do rótulo superior. |
| `LabelSpacing` | `Integer` | `4` | Espaçamento em pixels entre o rótulo e o campo. |
| `EnabledHelperText` | `Boolean` | `False` | Ativa a reserva de espaço e exibição do texto de ajuda inferior. |
| `HelperText` | `string` | `''` | Mensagem de orientação ou validação exibida abaixo do campo. |
| `HelperTextFont` | `TFont` | `Segoe UI, 8pt, Zinc-500` | Fonte do texto de ajuda. |
| `HelperTextAlignment` | `TAlignment` | `taLeftJustify` | Alinhamento do texto de ajuda (`taLeftJustify`, `taCenter`, `taRightJustify`). |

---

### 🗓️ Aparência do Calendário Flutuante (Popup)

| Propriedade | Tipo | Padrão | Descrição |
| :--- | :--- | :--- | :--- |
| `PopupRounding` | `Integer` | `12` | Raio de arredondamento da janela flutuante do calendário. |
| `PopupBackgroundColor` | `TColor` | `clWhite` | Cor de fundo do popup. |
| `PopupBorderColor` | `TColor` | `$00E7E4E4` | Cor da borda e divisórias internas do popup. |
| `AccentColor` | `TColor` | `$001B1818` | Cor de destaque para data selecionada e botão **Aplicar**. |
| `AccentTextColor` | `TColor` | `clWhite` | Cor do texto sobre `AccentColor`. |
| `RangeFillColor` | `TColor` | `$00F5F4F4` | Cor da faixa intermediária no modo `dpmRange`. |
| `TodayRingColor` | `TColor` | `$00EB6325` | Cor da borda de destaque da data atual (Blue-600). |
| `HoverDayColor` | `TColor` | `$00F5F4F4` | Cor de fundo ao passar o mouse sobre dias, meses, anos e botões. |
| `HeaderTextColor` | `TColor` | `$001B1818` | Cor dos textos principais do cabeçalho e dias ativos. |
| `WeekdayTextColor` | `TColor` | `$007A7171` | Cor dos nomes dos dias da semana e botão Limpar. |
| `OutsideMonthTextColor` | `TColor` | `$00AAA1A1` | Cor dos dias pertencentes ao mês anterior/seguinte. |
| `DisabledDayTextColor` | `TColor` | `$00D8D4D4` | Cor dos dias desabilitados. |

---

## ⚡ Eventos e Métodos Públicos

### Eventos

| Evento | Assinatura | Descrição |
| :--- | :--- | :--- |
| `OnChange` | `TNotifyEvent` | Disparado quando a data, intervalo, horário ou estado vazio é alterado. |
| `OnRangeChange` | `procedure(Sender: TObject; AStartDate, AEndDate: TDateTime) of object` | Disparado no modo `dpmRange` ao confirmar ou limpar um intervalo. |
| `OnPopupOpen` | `TNotifyEvent` | Disparado imediatamente após a abertura do calendário flutuante. |
| `OnPopupClose` | `TNotifyEvent` | Disparado imediatamente após o fechamento do calendário flutuante. |
| `OnDateDisabled` | `procedure(Sender: TObject; ADate: TDateTime; var ADisabled: Boolean) of object` | Permite desabilitar datas dinamicamente (ex: feriados nacionais). |

### Métodos Públicos

- `Clear`: limpa a data selecionada quando `AllowNull = True`.
- `OpenPopup` / `ClosePopup(ARestoreFocus: Boolean = False)`: abre ou fecha o calendário programaticamente.
- `IsPopupOpen: Boolean`: informa se o calendário flutuante está visível.
- `IsDateDisabled(ADate: TDateTime): Boolean`: avalia se uma data está bloqueada por `MinDate`, `MaxDate`, `DisableWeekends` ou `OnDateDisabled`.
- `FormattedText: string`: retorna o texto formatado atual conforme o `Mode`.

---

## 🧩 Tipos e Enumeradores

```pascal
type
  TFluiDatePickerMode = (
    dpmSingle,    // Seleção de data única
    dpmRange,     // Seleção de intervalo (Date .. EndDate)
    dpmDateTime   // Data + seletor integrado de Hora e Minuto
  );

  TFluiCalendarView = (
    cvDays,       // Grade de dias do mês
    cvMonths,     // Grade de meses do ano
    cvYears       // Grade de bloco de 12 anos
  );

  TFluiFirstDayOfWeek = (
    fdwSunday,    // Semana inicia no Domingo
    fdwMonday     // Semana inicia na Segunda-feira
  );

  TFluiCalendarIconPosition = (
    cipLeft,      // Ícone de calendário à esquerda
    cipRight      // Ícone de calendário à direita
  );
```

---

## 💻 Exemplo de Uso via Código

```pascal
uses
  System.SysUtils, Vcl.Graphics, FluiDatePicker4D;

procedure TFormPrincipal.ConfigurarDatePicker;
begin
  FluiDatePicker.Mode := dpmRange;
  FluiDatePicker.LabelCaption := 'Período da Viagem';
  FluiDatePicker.Placeholder := 'Selecione entrada e saída...';
  FluiDatePicker.EnabledHelperText := True;
  FluiDatePicker.HelperText := 'Finais de semana estão bloqueados.';

  // Restrições
  FluiDatePicker.MinDate := Date;
  FluiDatePicker.MaxDate := Date + 90;
  FluiDatePicker.DisableWeekends := True;
  FluiDatePicker.FirstDayOfWeek := fdwMonday;

  // Paleta personalizada (Blue-600 / Blue-50 em formato $00BBGGRR)
  FluiDatePicker.AccentColor := $00EB6325;
  FluiDatePicker.FocusedColor := $00EB6325;
  FluiDatePicker.RangeFillColor := $00FFF6EF;
  FluiDatePicker.Rounding := 8;
  FluiDatePicker.PopupRounding := 12;
end;
```

---

## 🖥️ Projeto Demo

<p align="center">
  <img src="assets/demo-preview.png" alt="Demonstração interativa do FluiDatePicker4D" width="820">
</p>

O repositório inclui uma aplicação VCL interativa em [`demo/`](demo/):

- Demonstra simultaneamente os 3 modos (`dpmSingle`, `dpmRange`, `dpmDateTime`).
- Permite alternar em tempo real:
  - `DisableWeekends`, `MinDate` / `MaxDate`, bloqueio customizado via `OnDateDisabled`, `FirstDayOfWeek` e `AllowNull`.
  - Paletas de cores pré-definidas (Zinc Dark, Ocean Blue, Emerald Green e Violet Accent).
  - Log completo de eventos (`OnChange`, `OnRangeChange`, `OnPopupOpen`, `OnPopupClose`).
- Compile `demo/DemoDatePicker.dpr` com `src` no Search Path.

---

## 🛠️ Tecnologias e Requisitos

- **Embarcadero Delphi:** Compatível com Delphi XE até Delphi 12 Athens (verificado em Delphi 10.3 Rio com 0 erros e 0 warnings).
- **Framework:** VCL puro com GDI+ nativo do Windows (`Winapi.GDIPAPI`, `Winapi.GDIPOBJ`).
- **Pacotes Requeridos:** `rtl`, `vcl`, `vclimg`.
- **Dependências Externas:** Nenhuma.

---

## 📄 Licença

Este projeto é disponibilizado sob a licença MIT. Sinta-se livre para usar, estudar, modificar e distribuir em projetos pessoais e comerciais.
