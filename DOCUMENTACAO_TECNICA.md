# Documentação Técnica - Detector de Bordas de Canny

## Índice

1. [Visão Geral](#visão-geral)
2. [Fundamentação Teórica](#fundamentação-teórica)
3. [Arquitetura da Implementação](#arquitetura-da-implementação)
4. [Especificação Técnica](#especificação-técnica)
5. [Análise de Algoritmo](#análise-de-algoritmo)
6. [Guia de Uso](#guia-de-uso)
7. [Problemas Identificados e Soluções](#problemas-identificados-e-soluções)
8. [Referências](#referências)

---

## Visão Geral

### Descrição do Projeto

Este projeto implementa o **algoritmo de detecção de bordas de Canny** em MATLAB, um dos métodos mais eficientes e amplamente utilizados em processamento digital de imagens e visão computacional.

### Objetivo

Detectar bordas em imagens digitais através de um processo multi-estágio que minimiza falsos positivos e produz bordas finas e bem conectadas.

### Características Principais

- Detecção de bordas robusta com redução de ruído
- Supressão não-máxima para bordas finas (1 pixel)
- Limiarização com histerese para bordas contínuas
- Configurável através de parâmetros de entrada

---

## Fundamentação Teórica

### O Algoritmo de Canny (1986)

Desenvolvido por **John F. Canny** em 1986, este algoritmo estabeleceu três critérios fundamentais para detecção ótima de bordas:

#### 1. Critério de Boa Detecção
- Minimizar falsos positivos (detecções incorretas)
- Minimizar falsos negativos (bordas não detectadas)

#### 2. Critério de Boa Localização
- Bordas detectadas devem estar o mais próximo possível das bordas reais
- Minimizar a distância entre pontos de borda detectados e reais

#### 3. Critério de Resposta Única
- Cada borda real deve gerar apenas uma detecção
- Reduzir múltiplas respostas para a mesma borda

### Conceitos Matemáticos

#### Gradiente de Imagem

O gradiente de uma imagem I(x,y) é um vetor bidimensional:

```
∇I = [∂I/∂x, ∂I/∂y]
```

**Magnitude do gradiente:**
```
|∇I| = √((∂I/∂x)² + (∂I/∂y)²)
```

**Direção do gradiente:**
```
θ = arctan(∂I/∂y / ∂I/∂x)
```

#### Filtro Gaussiano

Usado para suavização da imagem, definido como:

```
G(x,y) = (1/(2πσ²)) * e^(-(x²+y²)/(2σ²))
```

Onde:
- σ = desvio padrão (controla o nível de suavização)
- x, y = coordenadas espaciais

#### Operador Sobel

Aproxima a derivada da imagem usando convolução:

**Kernel horizontal (Gx):**
```
[-1  0  +1]
[-2  0  +2]
[-1  0  +1]
```

**Kernel vertical (Gy):**
```
[-1  -2  -1]
[ 0   0   0]
[+1  +2  +1]
```

---

## Arquitetura da Implementação

### Pipeline de Processamento

```
┌─────────────────┐
│  Imagem de      │
│  Entrada (I)    │
└────────┬────────┘
         │
         ▼
┌─────────────────────────┐
│ ETAPA 1:                │
│ Suavização Gaussiana    │
│ • Cria kernel Gaussiano │
│ • Aplica convolução     │
│ Output: I2              │
└────────┬────────────────┘
         │
         ▼
┌─────────────────────────┐
│ ETAPA 2:                │
│ Cálculo de Gradientes   │
│ • Operador Sobel X      │
│ • Operador Sobel Y      │
│ Output: Iu, Iv          │
└────────┬────────────────┘
         │
         ▼
┌─────────────────────────┐
│ ETAPA 3:                │
│ Magnitude e Direção     │
│ • M = √(Iu² + Iv²)      │
│ • p = atan2(Iv, Iu)     │
│ Output: M, p            │
└────────┬────────────────┘
         │
         ▼
┌─────────────────────────┐
│ ETAPA 4:                │
│ Supressão Não-Máxima    │
│ • Quantiza direções     │
│ • Compara vizinhos      │
│ • Preserva máximos      │
│ Output: Gn              │
└────────┬────────────────┘
         │
         ▼
┌─────────────────────────┐
│ ETAPA 5:                │
│ Limiarização Histerese  │
│ • Limiar alto (th)      │
│ • Limiar baixo (tl)     │
│ • Propagação            │
│ Output: Gnh, Gnl        │
└────────┬────────────────┘
         │
         ▼
┌─────────────────┐
│ Imagem de Bordas│
│ (Ib)            │
└─────────────────┘
```

### Estrutura de Dados

| Variável | Tipo | Dimensão | Descrição |
|----------|------|----------|-----------|
| I | double/uint8 | M×N×C | Imagem de entrada (C=1 para grayscale, C=3 para RGB) |
| I2 | double | M×N | Imagem suavizada |
| K | double | w×w | Kernel Gaussiano |
| ku, kv | double | 3×3 | Kernels Sobel horizontal e vertical |
| Iu, Iv | double | M×N | Gradientes em x e y |
| M | double | M×N | Magnitude do gradiente |
| p | double | M×N | Direção do gradiente (graus) |
| Gn | double | M×N | Gradientes após supressão não-máxima |
| Gnh | logical | M×N | Bordas fortes (high threshold) |
| Gnl | logical | M×N | Bordas fracas (low threshold) |
| Ib | logical | M×N | Imagem binária final de bordas |

---

## Especificação Técnica

### Função Principal

```matlab
function Ib = bordaCanny(I, w, th, tl)
```

### Parâmetros de Entrada

| Parâmetro | Tipo | Restrições | Descrição |
|-----------|------|------------|-----------|
| **I** | matriz numérica | M×N ou M×N×3 | Imagem de entrada. Pode ser grayscale ou RGB. |
| **w** | inteiro | w > 0, ímpar | Tamanho da janela do filtro Gaussiano. Valores típicos: 3, 5, 7, 9. |
| **th** | double | 0 < th < max(M) | Limiar alto para bordas fortes. Valores típicos: 0.1-0.3 (para imagens normalizadas 0-1). |
| **tl** | double | 0 < tl < th | Limiar baixo para bordas fracas. Recomendado: th/2 ou th/3. |

### Parâmetros de Saída

| Parâmetro | Tipo | Dimensão | Descrição |
|-----------|------|----------|-----------|
| **Ib** | logical | M×N | Imagem binária de bordas. 1 = borda, 0 = fundo. |

### Complexidade Computacional

| Etapa | Complexidade | Descrição |
|-------|--------------|-----------|
| Suavização Gaussiana | O(n·w²) | n = número de pixels, dominante |
| Cálculo de gradientes | O(n) | Convolução com kernel 3×3 |
| Magnitude e direção | O(n) | Operações elemento a elemento |
| Supressão não-máxima | O(n) | Loop sobre todos os pixels |
| Histerese | O(n) | No pior caso, visita todos os pixels |
| **TOTAL** | **O(n·w²)** | Dominado pela convolução Gaussiana |

**Complexidade de Espaço:** O(n)

---

## Análise de Algoritmo

### Etapa 1: Suavização Gaussiana

#### Objetivo
Reduzir ruído na imagem para evitar detecção de falsas bordas causadas por variações aleatórias de intensidade.

#### Implementação

```matlab
sig = (w-1)/6;
K = fspecial('gaussian', w, sig);
I2 = filter2(K, I2, 'same');
```

#### Análise

**Escolha do σ (sigma):**
- Fórmula: `σ = (w-1)/6`
- Justificativa: Em uma distribuição Gaussiana, ±3σ contém 99.7% dos dados
- Para janela de tamanho w: `w = 6σ + 1` → `σ = (w-1)/6`

**Efeito do parâmetro w:**
- w pequeno (3-5): preserva detalhes, mais sensível a ruído
- w grande (7-11): reduz mais ruído, pode borrar bordas reais

**Trade-off:**
- Suavização excessiva → perda de bordas fracas
- Suavização insuficiente → muitas falsas detecções

### Etapa 2: Cálculo de Gradientes (Sobel)

#### Objetivo
Detectar mudanças abruptas de intensidade que caracterizam bordas.

#### Implementação

```matlab
ku = [-1 0 1; -2 0 2; -1 0 1];
kv = ku';
Iu = filter2(ku, I2, 'same');
Iv = filter2(kv, I2, 'same');
```

#### Análise

**Por que Sobel?**
1. **Suavização embutida**: combina diferenciação com suavização Gaussiana
2. **Robustez**: menos sensível a ruído que operadores simples (como Roberts)
3. **Eficiência**: implementação rápida via convolução

**Interpretação:**
- Iu (gradiente horizontal): detecta bordas verticais (mudanças em x)
- Iv (gradiente vertical): detecta bordas horizontais (mudanças em y)

### Etapa 3: Magnitude e Direção

#### Objetivo
Calcular a força e orientação de cada borda candidata.

#### Implementação

```matlab
M = sqrt(Iu.^2 + Iv.^2);
p = atan2d(Iv, Iu);
```

#### Análise

**Magnitude (M):**
- Representa a "força" da borda
- Valores altos: transição abrupta (borda forte)
- Valores baixos: mudança suave (não-borda ou borda fraca)

**Direção (p):**
- Ângulo em graus no intervalo [-180°, 180°]
- **IMPORTANTE**: direção do gradiente é perpendicular à borda
- Usado na supressão não-máxima para comparar pixels na direção correta

**Escolha de atan2d:**
- atan2d considera sinais de Iu e Iv (quadrante correto)
- Evita divisão por zero (diferente de atan(Iv/Iu))

### Etapa 4: Supressão Não-Máxima

#### Objetivo
Afinar bordas grossas para 1 pixel de espessura, preservando apenas máximos locais.

#### Implementação

Quantiza direções em 8 setores (45° cada) e compara com vizinhos apropriados:

```matlab
% Exemplo: Direção horizontal (0° ± 22.5°)
if (p(j,i) > -22.5 && p(j,i) < 22.5)
    p_baixo = M(j, i+1);  % Vizinho à direita
    p_cima = M(j, i-1);   % Vizinho à esquerda
end

% Preserva apenas se for máximo local
if (M(j,i) > p_cima && M(j,i) > p_baixo)
    Gn(j,i) = M(j,i);
end
```

#### Análise

**Quantização de direções:**

| Setor | Intervalo de ângulos | Direção | Vizinhos comparados |
|-------|---------------------|---------|---------------------|
| 1 | -22.5° a 22.5° | Horizontal → | (j, i-1) e (j, i+1) |
| 2 | -67.5° a -22.5° | Diagonal ↗ | (j+1, i-1) e (j-1, i+1) |
| 3 | -112.5° a -67.5° | Vertical ↑ | (j-1, i) e (j+1, i) |
| 4 | -157.5° a -112.5° | Diagonal ↖ | (j-1, i-1) e (j+1, i+1) |
| 5 | 157.5° a 180° ou -180° a -157.5° | Horizontal ← | (j, i-1) e (j, i+1) |
| 6 | 112.5° a 157.5° | Diagonal ↙ | (j+1, i-1) e (j-1, i+1) |
| 7 | 67.5° a 112.5° | Vertical ↓ | (j-1, i) e (j+1, i) |
| 8 | 22.5° a 67.5° | Diagonal ↘ | (j-1, i-1) e (j+1, i+1) |

**Resultado:**
- Bordas finas (1 pixel)
- Elimina respostas múltiplas
- Preserva apenas picos de magnitude

### Etapa 5: Limiarização com Histerese

#### Objetivo
Classificar pixels em bordas fortes, fracas e não-bordas, mantendo conectividade.

#### Implementação

```matlab
% Bordas fortes (confiáveis)
Gnh = (Gn >= th);

% Bordas fracas (potenciais)
Gnl = (Gn >= tl);
Gnl = Gnl - Gnh;

% Propagação (implementação atual tem bug - ver seção de problemas)
% Idealmente: bordas fracas conectadas a fortes são promovidas
```

#### Análise

**Conceito de histerese:**

1. **Limiar alto (th)**: define bordas fortes (alta confiança)
2. **Limiar baixo (tl)**: define bordas fracas candidatas
3. **Propagação**: bordas fracas são mantidas apenas se conectadas a fortes

**Vantagens:**
- Reduz fragmentação de bordas
- Mantém continuidade visual
- Elimina ruído isolado

**Escolha de limiares:**
- th muito alto: perde bordas reais
- tl muito baixo: inclui muito ruído
- Relação típica: `tl = th/2` ou `tl = th/3`

**Métodos para determinar limiares:**
1. **Manual**: análise visual (usado nesta implementação)
2. **Automático**: baseado em histograma ou percentis
3. **Adaptativo**: varia localmente na imagem

---

## Guia de Uso

### Exemplo 1: Uso Básico

```matlab
% Carregar imagem
img = imread('exemplo.jpg');

% Converter para escala de cinza (se necessário)
if size(img, 3) == 3
    img = rgb2gray(img);
end

% Converter para double normalizado [0, 1]
img = im2double(img);

% Aplicar detector de Canny
% w=5: janela Gaussiana média
% th=0.2: limiar alto moderado
% tl=0.1: limiar baixo = th/2
bordas = bordaCanny(img, 5, 0.2, 0.1);

% Visualizar resultado
figure;
subplot(1,2,1); imshow(img); title('Imagem Original');
subplot(1,2,2); imshow(bordas); title('Bordas Detectadas');
```

### Exemplo 2: Ajuste de Parâmetros

```matlab
% Imagem com muito ruído - aumentar suavização
bordas_suave = bordaCanny(img, 9, 0.25, 0.1);

% Imagem limpa - preservar detalhes
bordas_detalhada = bordaCanny(img, 3, 0.15, 0.05);

% Comparação
figure;
subplot(1,3,1); imshow(img); title('Original');
subplot(1,3,2); imshow(bordas_suave); title('w=9, menos detalhes');
subplot(1,3,3); imshow(bordas_detalhada); title('w=3, mais detalhes');
```

### Exemplo 3: Determinação Automática de Limiares

```matlab
function [th, tl] = calcularLimiares(M)
    % M: matriz de magnitudes de gradiente

    % Método 1: Baseado em percentis
    th = prctile(M(:), 90);  % Top 10% como bordas fortes
    tl = prctile(M(:), 70);  % Top 30% como candidatas

    % Método 2: Baseado em média e desvio padrão
    media = mean(M(:));
    sigma = std(M(:));
    th = media + 1.5*sigma;
    tl = media + 0.5*sigma;
end

% Uso
img = im2double(imread('exemplo.jpg'));
I2 = imgaussfilt(img, 1);
[Iu, Iv] = imgradientxy(I2, 'sobel');
M = sqrt(Iu.^2 + Iv.^2);
[th, tl] = calcularLimiares(M);
bordas = bordaCanny(img, 5, th, tl);
```

### Exemplo 4: Processamento em Lote

```matlab
% Processar múltiplas imagens
arquivos = dir('imagens/*.jpg');
resultados = cell(length(arquivos), 1);

for i = 1:length(arquivos)
    img = imread(fullfile('imagens', arquivos(i).name));
    img = im2double(rgb2gray(img));

    % Aplicar detector
    bordas = bordaCanny(img, 5, 0.2, 0.1);

    % Salvar resultado
    resultados{i} = bordas;
    imwrite(bordas, fullfile('resultados', ['bordas_' arquivos(i).name]));
end
```

### Recomendações de Parâmetros

| Tipo de Imagem | w | th | tl | Observações |
|----------------|---|----|----|-------------|
| Imagem limpa, alto contraste | 3 | 0.15 | 0.05 | Preserva detalhes finos |
| Imagem com ruído moderado | 5 | 0.20 | 0.10 | Configuração balanceada |
| Imagem muito ruidosa | 7-9 | 0.25 | 0.12 | Maior suavização |
| Imagem médica (raio-X, MRI) | 5-7 | 0.15 | 0.07 | Preserva estruturas anatômicas |
| Imagem satélite | 7 | 0.18 | 0.09 | Reduz ruído atmosférico |
| Foto natural | 5 | 0.20 | 0.10 | Uso geral |

---

## Problemas Identificados e Soluções

### Problema 1: Bug na Limiarização com Histerese

#### Descrição do Bug

No código original (linhas 228-243), há dois erros na implementação da histerese:

```matlab
% CÓDIGO ATUAL (INCORRETO)
for j = 2:M1-1
    for i = 2:N-1
        for u = j-1:j+1
            for v = j-1:j+1  % ❌ BUG: deveria ser i-1:i+1
                if (Gnl(u,v) == 1)
                    Gnl(u,v) = 1;  % ❌ Redundante
                else
                    Gnl(u,v) = 0;  % ❌ Redundante
                end
            end
        end
    end
end
```

**Erros identificados:**
1. Loop interno usa `v = j-1:j+1` em vez de `v = i-1:i+1`
2. Não verifica conectividade com bordas fortes (Gnh)
3. Operações redundantes (não alteram valores)

#### Impacto

- Histerese não funciona adequadamente
- Bordas fracas não são propagadas corretamente
- Resultado: bordas fragmentadas e ruído residual

#### Solução Proposta

**Opção 1: Implementação Iterativa**

```matlab
% Inicializa imagem de saída com bordas fortes
Ib = Gnh;

% Propaga conectividade das bordas fortes
alterado = true;
while alterado
    alterado = false;
    for j = 2:M1-1
        for i = 2:N-1
            if Ib(j,i) == 1  % Se é borda forte ou já validada
                % Verifica vizinhança 3x3
                for u = j-1:j+1
                    for v = i-1:i+1
                        if Gnl(u,v) == 1  % Se vizinho é borda fraca
                            Ib(u,v) = 1;  % Promove para borda validada
                            alterado = true;
                        end
                    end
                end
            end
        end
    end
end
```

**Opção 2: Implementação com Fila (Mais Eficiente)**

```matlab
% Cria imagem de saída
Ib = Gnh;

% Fila de pixels fortes
[lin, col] = find(Gnh == 1);
fila = [lin, col];
idx = 1;

% Propagação BFS (Breadth-First Search)
while idx <= size(fila, 1)
    j = fila(idx, 1);
    i = fila(idx, 2);

    % Verifica vizinhança 8-conectada
    for dj = -1:1
        for di = -1:1
            u = j + dj;
            v = i + di;

            % Verifica limites
            if u >= 1 && u <= M1 && v >= 1 && v <= N
                % Se vizinho é borda fraca e ainda não validado
                if Gnl(u,v) == 1 && Ib(u,v) == 0
                    Ib(u,v) = 1;  % Valida borda fraca
                    fila = [fila; u, v];  % Adiciona à fila
                end
            end
        end
    end

    idx = idx + 1;
end
```

**Opção 3: Usando Morfologia (Mais Simples)**

```matlab
% Dilata bordas fortes
se = strel('square', 3);  % Elemento estruturante 3x3
Gnh_dilatada = imdilate(Gnh, se);

% Mantém apenas bordas fracas conectadas
Gnl_conectadas = Gnl & Gnh_dilatada;

% Resultado final
Ib = Gnh | Gnl_conectadas;
```

### Problema 2: Falta de Validação de Entrada

#### Descrição

Código não valida parâmetros de entrada, podendo causar erros em runtime.

#### Solução

```matlab
function Ib = bordaCanny(I, w, th, tl)
    % Validação de entrada

    % 1. Verificar tipo de I
    if ~isnumeric(I)
        error('bordaCanny:invalidInput', 'I deve ser uma matriz numérica');
    end

    % 2. Converter RGB para grayscale se necessário
    if size(I, 3) == 3
        warning('bordaCanny:rgbInput', 'Convertendo imagem RGB para escala de cinza');
        I = rgb2gray(I);
    end

    % 3. Normalizar para [0, 1]
    if max(I(:)) > 1
        I = im2double(I);
    end

    % 4. Verificar tamanho da janela
    if mod(w, 2) == 0
        error('bordaCanny:invalidW', 'w deve ser ímpar');
    end
    if w < 3
        error('bordaCanny:invalidW', 'w deve ser >= 3');
    end

    % 5. Verificar limiares
    if th <= tl
        error('bordaCanny:invalidThresholds', 'th deve ser maior que tl');
    end
    if th <= 0 || tl <= 0
        error('bordaCanny:invalidThresholds', 'Limiares devem ser positivos');
    end

    % ... resto do código ...
end
```

### Problema 3: Eficiência com Imagens Grandes

#### Descrição

Loops aninhados na supressão não-máxima e histerese são lentos para imagens grandes.

#### Solução: Vetorização

```matlab
% SUPRESSÃO NÃO-MÁXIMA VETORIZADA
% Em vez de loops, usar operações matriciais

% Quantiza direções para 0-7 (8 setores)
p_quant = mod(round((p + 22.5) / 45), 8);

% Cria versões deslocadas de M para cada direção
M_pad = padarray(M, [1 1], 0);
vizinhos = zeros([size(M), 16]);  % 2 vizinhos x 8 direções

% Pré-calcula todos os deslocamentos
shifts = {[0 1], [1 1], [1 0], [1 -1], [0 -1], [-1 -1], [-1 0], [-1 1]};
for dir = 0:7
    shift1 = shifts{dir+1};
    shift2 = -shift1;

    % Extrai vizinhos
    vizinhos(:,:,dir*2+1) = M_pad(2+shift1(1):end-1+shift1(1), ...
                                    2+shift1(2):end-1+shift1(2));
    vizinhos(:,:,dir*2+2) = M_pad(2+shift2(1):end-1+shift2(1), ...
                                    2+shift2(2):end-1+shift2(2));
end

% Supressão
Gn = zeros(size(M));
for dir = 0:7
    mask = (p_quant == dir);
    v1 = vizinhos(:,:,dir*2+1);
    v2 = vizinhos(:,:,dir*2+2);
    Gn(mask) = M(mask) .* (M(mask) > v1(mask) & M(mask) > v2(mask));
end
```

### Problema 4: Tratamento de Bordas da Imagem

#### Descrição

Pixels nas bordas da imagem (primeira/última linha/coluna) não são processados.

#### Solução

```matlab
% Adicionar padding antes do processamento
pad_size = ceil(w/2);
I_pad = padarray(I, [pad_size, pad_size], 'replicate');

% Processar imagem com padding
% ...

% Remover padding do resultado final
Ib = Ib(pad_size+1:end-pad_size, pad_size+1:end-pad_size);
```

---

## Comparação com Implementações Nativas

### MATLAB edge()

O MATLAB fornece a função `edge()` com suporte a Canny:

```matlab
% Função nativa do MATLAB
bordas_matlab = edge(img, 'Canny', [tl th]);

% Nossa implementação
bordas_custom = bordaCanny(img, 5, th, tl);

% Comparação
figure;
subplot(1,2,1); imshow(bordas_matlab); title('MATLAB edge()');
subplot(1,2,2); imshow(bordas_custom); title('bordaCanny()');
```

**Diferenças:**
1. `edge()` usa determinação automática de limiares por padrão
2. `edge()` é otimizada (implementada em C++)
3. `edge()` pode calcular gradientes com maior precisão (derivadas de Gaussiana)
4. Nossa implementação expõe parâmetros explicitamente (melhor para aprendizado)

---

## Aplicações Práticas

### 1. Visão Computacional

- **Detecção de objetos**: pré-processamento para segmentação
- **Reconhecimento de padrões**: extração de características
- **Rastreamento**: detecção de contornos em vídeo

### 2. Imagens Médicas

- **Segmentação de órgãos**: delineamento de estruturas anatômicas
- **Detecção de tumores**: identificação de massas anormais
- **Análise de raio-X**: detecção de fraturas

### 3. Sensoriamento Remoto

- **Análise de satélite**: detecção de estradas, rios, edificações
- **Mapeamento**: extração de features geográficas
- **Monitoramento ambiental**: detecção de mudanças

### 4. Robótica

- **Navegação**: detecção de obstáculos
- **Manipulação**: reconhecimento de objetos
- **Inspeção**: detecção de defeitos

---

## Melhorias Futuras

### 1. Determinação Automática de Parâmetros

Implementar métodos adaptativos:
- Limiares baseados em método de Otsu
- Estimação de σ baseada em análise de ruído
- Seleção automática de w baseada em resolução

### 2. Processamento Multi-escala

```matlab
function bordas = cannyMultiescala(I, escalas)
    bordas_total = zeros(size(I));

    for s = escalas
        w = 2*ceil(3*s) + 1;  % Janela proporcional à escala
        bordas_s = bordaCanny(I, w, 0.2, 0.1);
        bordas_total = bordas_total | bordas_s;
    end

    bordas = bordas_total;
end
```

### 3. Paralelização

```matlab
% Processar regiões da imagem em paralelo
parfor bloco = 1:num_blocos
    bordas_bloco{bloco} = bordaCanny(I_bloco{bloco}, w, th, tl);
end
```

### 4. Suporte a Imagens Coloridas

```matlab
% Processar cada canal e combinar
R = bordaCanny(I(:,:,1), w, th, tl);
G = bordaCanny(I(:,:,2), w, th, tl);
B = bordaCanny(I(:,:,3), w, th, tl);
bordas = R | G | B;  % União de bordas
```

---

## Testes e Validação

### Casos de Teste

#### Teste 1: Imagem Sintética (Quadrado)

```matlab
% Criar imagem teste
img_teste = zeros(100, 100);
img_teste(25:75, 25:75) = 1;

% Aplicar detector
bordas = bordaCanny(img_teste, 3, 0.3, 0.1);

% Validar: deve detectar 4 linhas (bordas do quadrado)
assert(sum(bordas(:)) > 0, 'Nenhuma borda detectada');
```

#### Teste 2: Imagem com Ruído

```matlab
% Imagem com ruído Gaussiano
img_ruido = imnoise(img_teste, 'gaussian', 0, 0.01);

% Comparar detecções
bordas_limpa = bordaCanny(img_teste, 5, 0.2, 0.1);
bordas_ruido = bordaCanny(img_ruido, 5, 0.2, 0.1);

% Calcular similaridade
similaridade = sum(bordas_limpa(:) & bordas_ruido(:)) / sum(bordas_limpa(:));
fprintf('Similaridade: %.2f%%\n', similaridade*100);
```

#### Teste 3: Benchmark de Performance

```matlab
% Medir tempo de execução
tamanhos = [128, 256, 512, 1024];
tempos = zeros(length(tamanhos), 1);

for i = 1:length(tamanhos)
    img = rand(tamanhos(i), tamanhos(i));

    tic;
    bordas = bordaCanny(img, 5, 0.2, 0.1);
    tempos(i) = toc;

    fprintf('%dx%d: %.4f segundos\n', tamanhos(i), tamanhos(i), tempos(i));
end
```

---

## Referências

### Artigos Científicos

1. **Canny, J. (1986)**. "A Computational Approach to Edge Detection".
   *IEEE Transactions on Pattern Analysis and Machine Intelligence*, Vol. PAMI-8, No. 6, pp. 679-698.

2. **Deriche, R. (1987)**. "Using Canny's criteria to derive a recursively implemented optimal edge detector".
   *International Journal of Computer Vision*, 1(2), 167-187.

3. **Gonzalez, R. C., & Woods, R. E. (2018)**. "Digital Image Processing" (4th ed.).
   Pearson Education. Capítulo 10: Segmentação de Imagens.

### Recursos Online

4. **MATLAB Documentation**: Edge Detection
   https://www.mathworks.com/help/images/edge-detection.html

5. **OpenCV Documentation**: Canny Edge Detection
   https://docs.opencv.org/master/da/d22/tutorial_py_canny.html

6. **Computer Vision: Algorithms and Applications** (Szeliski, 2010)
   http://szeliski.org/Book/

### Implementações de Referência

7. **OpenCV**: cv::Canny (implementação em C++)
   https://github.com/opencv/opencv/blob/master/modules/imgproc/src/canny.cpp

8. **scikit-image**: canny (implementação em Python)
   https://github.com/scikit-image/scikit-image/blob/main/skimage/feature/_canny.py

---

## Apêndices

### Apêndice A: Código Completo Corrigido

Para uma versão corrigida da função com todas as melhorias, consulte:
`bordaCanny_corrigido.m` (a ser implementado)

### Apêndice B: Exemplos de Resultados

Consulte a pasta `exemplos/` para imagens de teste e resultados esperados.

### Apêndice C: Glossário

**Borda**: Limite entre regiões de intensidade significativamente diferente em uma imagem.

**Gradiente**: Vetor que aponta na direção de maior taxa de variação de intensidade.

**Convolução**: Operação matemática que combina duas funções (imagem e kernel).

**Histerese**: Técnica que usa dois limiares para decisão binária com memória.

**Supressão não-máxima**: Processo de afinamento que mantém apenas máximos locais.

**Kernel**: Matriz pequena usada em operações de convolução (também chamado de filtro).

**Limiar (Threshold)**: Valor usado para binarizar uma imagem (acima/abaixo).

---

## Informações de Contato

**Autor**: [Seu Nome]
**Email**: [seu.email@exemplo.com]
**Data de Criação**: 13 de Novembro de 2025
**Versão**: 1.0
**Licença**: MIT License

---

**Fim da Documentação Técnica**
