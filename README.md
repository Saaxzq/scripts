# Scripts

Automações e utilitários que fiz para o dia a dia de suporte de TI, organização de arquivos e estudo.

| Script | Linguagem | O que faz |
|---|---|---|
| [Organizador de arquivos](organizador-de-arquivos) | PowerShell | Separa por tipo os arquivos soltos da Área de Trabalho, Downloads e Documentos |
| [Gerador de chamados](gerador-de-chamados) | Python | Cria uma base fictícia de 1.800 chamados de TI |
| [Teste de microfone](teste-de-microfone) | Python | Lista os microfones do PC e grava um áudio de teste |
| [Monitor de chamados](https://github.com/Saaxzq/python-script-gestor) | Python | Verifica um sistema interno a cada 5 minutos e avisa por e-mail (repositório próprio) |

## Organizador de arquivos

Para usar no Windows, dê dois cliques em `Organizar.bat`. Ele mostra uma prévia e só move os arquivos se você confirmar com `S`.

- Não entra em pastas que já existem e não mexe em atalhos.
- Se já existir um arquivo com o mesmo nome no destino, renomeia para `nome (2)`.
- Guarda um registro do que moveu. Para voltar atrás, use `Desfazer.bat`.

## Gerador de chamados

```bash
pip install pandas openpyxl
python gerador-de-chamados/gerar_dados.py
```

Os arquivos `chamados.csv` e `chamados.xlsx` saem em `gerador-de-chamados/dados/`. Todos os dados são inventados.

## Teste de microfone

```bash
pip install SpeechRecognition PyAudio
python teste-de-microfone/listar_microfones.py
python teste-de-microfone/gravar_teste.py
```

O segundo script grava até 5 segundos do microfone padrão em `teste_minimy.wav`.
