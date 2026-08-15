# acsm2epub

Dois scripts bash simples para transformar livros digitais em EPUB "limpo" (sem DRM) a partir de duas origens comuns:

- **`acsm2epub.sh`** — baixa e converte um arquivo `.acsm` (o "vale-livro" que a Adobe/Kobo/bibliotecas digitais entregam) em um EPUB sem DRM.
- **`pdf2epub.sh`** — converte um PDF comum em EPUB, usando o Calibre.

## Por que isso existe?

Quando você "compra" ou empresta um e-book em plataformas como Adobe Digital Editions, Kobo ou bibliotecas públicas (ex.: sistemas que usam Adobe Content Server), você geralmente não recebe o EPUB diretamente. Você recebe um arquivo `.acsm`, que é só um "ticket" de download protegido por DRM (Digital Rights Management). Esse ticket precisa ser trocado por um EPUB de verdade usando ferramentas compatíveis com o protocolo da Adobe, e o EPUB resultante vem criptografado (DRM), só podendo ser lido em apps autorizados.

O `acsm2epub.sh` automatiza esse fluxo inteiro: baixa o EPUB (ou PDF) protegido a partir do `.acsm` e remove o DRM, deixando o arquivo livre para ser lido em qualquer leitor (Kindle, Kobo físico, tablets, etc.) ou convertido para outros formatos.

Já o `pdf2epub.sh` resolve outro problema comum: livros que você só tem em PDF (por exemplo, PDFs gerados a partir do próprio fluxo acima, ou baixados de outro lugar) costumam ter reflow ruim em leitores de e-book. O EPUB se adapta melhor ao tamanho da tela e permite ajustar fonte, espaçamento etc. Esse script usa o `ebook-convert` do Calibre para fazer essa conversão.

> ⚠️ **Aviso legal:** remover DRM de um arquivo pode violar os termos de uso do serviço de onde ele veio e, dependendo da sua jurisdição, a legislação local de direitos autorais. Use estes scripts apenas em livros que você tem o direito de ler/possuir, para fins pessoais (backup, uso em outro dispositivo, acessibilidade), e por sua conta e risco.

## Pré-requisitos

### Para `acsm2epub.sh`

- **[libgourou](https://forge.soutade.fr/soutade/libgourou)** compilado, com os utilitários `adept_activate`, `acsmdownloader` e `adept_remove` disponíveis em `~/src/libgourou/utils/`.
  - Se você compilou o libgourou em outro caminho, ajuste a variável `GOUROU_DIR` no início do script.
- Um sistema Linux (ou compatível com bash) com as bibliotecas do libgourou acessíveis via `LD_LIBRARY_PATH` (o script já faz isso apontando para `GOUROU_DIR`).

### Para `pdf2epub.sh`

- **[Calibre](https://calibre-ebook.com/)** instalado, com o binário `ebook-convert` disponível no `PATH`.
  - Em distros baseadas em Debian/Ubuntu: `sudo apt install calibre`
  - Ou instale a partir do site oficial do Calibre.

## Como usar

### 1. Converter um `.acsm` em EPUB sem DRM

```bash
./acsm2epub.sh caminho/para/URLLink.acsm [pasta_de_saida]
```

- **`caminho/para/URLLink.acsm`** (obrigatório): o arquivo `.acsm` baixado do site da livraria/biblioteca.
- **`pasta_de_saida`** (opcional): onde salvar o EPUB final. Se omitido, usa a mesma pasta do arquivo `.acsm`.

O que o script faz, passo a passo:

1. Verifica se já existe um "device" ativado no libgourou (`~/.config/adept/activation.xml`). Se não existir, ativa um device anônimo automaticamente (`adept_activate -a`), necessário para poder baixar o conteúdo.
2. Usa o `acsmdownloader` para baixar o e-book protegido (EPUB ou PDF, dependendo da origem) a partir do `.acsm`, salvando na pasta de saída.
3. Identifica automaticamente o arquivo mais recente baixado na pasta (`.epub` ou `.pdf`).
4. Usa o `adept_remove` para remover o DRM desse arquivo, deixando-o pronto para uso.

**Exemplo:**

```bash
./acsm2epub.sh ~/Downloads/URLLink.acsm ~/Livros
```

### 2. Converter um PDF em EPUB

```bash
./pdf2epub.sh caminho/para/livro.pdf [pasta_de_saida]
```

- **`caminho/para/livro.pdf`** (obrigatório): o arquivo PDF que você quer converter.
- **`pasta_de_saida`** (opcional): onde salvar o EPUB gerado. Se omitido, usa a mesma pasta do PDF.

O script gera um arquivo `.epub` com o mesmo nome do PDF, usando o `ebook-convert` do Calibre.

**Exemplo:**

```bash
./pdf2epub.sh ~/Livros/meu-livro.pdf
```

### Combinando os dois

Se o `.acsm` te entregar um PDF protegido (em vez de EPUB), o fluxo típico é:

```bash
./acsm2epub.sh ~/Downloads/URLLink.acsm ~/Livros   # baixa e remove DRM (gera .pdf ou .epub sem DRM)
./pdf2epub.sh ~/Livros/livro-sem-drm.pdf            # se o resultado foi PDF, converte para EPUB
```

## Configuração

No topo do `acsm2epub.sh` há a variável:

```bash
GOUROU_DIR="$HOME/src/libgourou"
```

Ajuste esse caminho para onde você compilou/instalou o libgourou, caso não seja `~/src/libgourou`.

## Tratamento de erros

Ambos os scripts usam `set -euo pipefail`, ou seja, param imediatamente ao primeiro erro (comando inexistente, variável não definida, falha em qualquer parte de um pipe), evitando continuar em um estado inconsistente. Eles também validam:

- Se o arquivo de entrada (`.acsm` ou `.pdf`) existe.
- Se as ferramentas necessárias (`ebook-convert`, utilitários do libgourou) estão disponíveis.
- Se o download/conversão de fato produziu um arquivo de saída.

## Licença

Sinta-se livre para usar, adaptar e redistribuir estes scripts. Nenhuma licença formal foi definida — adicione uma (MIT, por exemplo) se for necessário para o seu caso de uso.
