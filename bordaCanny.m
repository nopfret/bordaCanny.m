%==============================================================================
% DETECTOR DE BORDAS DE CANNY
%==============================================================================
% Implementação do algoritmo de detecção de bordas de Canny, um dos
% algoritmos mais eficientes e amplamente utilizados em processamento de
% imagens e visão computacional.
%
% DESCRIÇÃO:
%   O algoritmo de Canny detecta bordas através de um processo em múltiplas
%   etapas que inclui suavização, cálculo de gradientes, supressão não-máxima
%   e limiarização com histerese.
%
% SINTAXE:
%   Ib = bordaCanny(I, w, th, tl)
%
% PARÂMETROS DE ENTRADA:
%   I  - Imagem de entrada (matriz 2D ou 3D)
%        Pode ser em escala de cinza ou colorida
%   w  - Tamanho da janela do filtro Gaussiano (inteiro ímpar)
%        Determina o nível de suavização aplicado à imagem
%   th - Limiar alto (threshold high) para detecção de bordas fortes
%        Valores típicos: 0.1 a 0.3 (para imagens normalizadas)
%   tl - Limiar baixo (threshold low) para detecção de bordas fracas
%        Deve ser menor que th, tipicamente th/2 ou th/3
%
% PARÂMETROS DE SAÍDA:
%   Ib - Imagem binária contendo as bordas detectadas
%        1 = borda, 0 = não-borda
%
% ETAPAS DO ALGORITMO:
%   1. Suavização Gaussiana - reduz ruído
%   2. Cálculo de Gradientes - usa operador Sobel
%   3. Magnitude e Direção - calcula intensidade e orientação
%   4. Supressão Não-Máxima - afinamento de bordas
%   5. Limiarização com Histerese - detecção final de bordas
%
% EXEMPLO DE USO:
%   img = imread('imagem.jpg');
%   bordas = bordaCanny(img, 5, 0.2, 0.1);
%   imshow(bordas);
%
% REFERÊNCIAS:
%   Canny, J. (1986). "A Computational Approach to Edge Detection".
%   IEEE Transactions on Pattern Analysis and Machine Intelligence.
%
% AUTOR: [Seu nome]
% DATA: 2025
%==============================================================================

function Ib = bordaCanny(I, w, th, tl)

    %==========================================================================
    % ETAPA 1: SUAVIZAÇÃO GAUSSIANA
    %==========================================================================
    % Objetivo: Reduzir o ruído na imagem para evitar detecção de falsas bordas
    % Método: Aplicação de filtro Gaussiano 2D
    %--------------------------------------------------------------------------

    I2 = I;  % Cria cópia da imagem original

    % Cálculo do desvio padrão (sigma) do filtro Gaussiano
    % Regra empírica: sigma = (w-1)/6
    % Garante que 99.7% da distribuição Gaussiana esteja dentro da janela
    sig = (w-1)/6;

    % Criação do kernel Gaussiano 2D
    % fspecial gera uma matriz de convolução Gaussiana
    % Parâmetros: tipo ('gaussian'), tamanho (w x w), desvio padrão (sig)
    K = fspecial('gaussian', w, sig);

    % Aplicação do filtro Gaussiano à imagem
    % filter2: convolução 2D
    % 'same': mantém o tamanho original da imagem
    I2 = filter2(K, I2, 'same');


    %==========================================================================
    % ETAPA 2: CÁLCULO DOS GRADIENTES (OPERADOR SOBEL)
    %==========================================================================
    % Objetivo: Calcular a taxa de variação de intensidade em x e y
    % Método: Operadores Sobel para detecção de mudanças de intensidade
    %--------------------------------------------------------------------------

    % Operador Sobel na direção horizontal (detecta bordas verticais)
    % Kernel que enfatiza mudanças na direção x
    ku = [-1  0  1;
          -2  0  2;
          -1  0  1];

    % Operador Sobel na direção vertical (detecta bordas horizontais)
    % Transposta do kernel horizontal
    kv = ku';

    % Aplicação dos operadores Sobel
    % Iu: gradiente na direção horizontal (derivada em x)
    % Iv: gradiente na direção vertical (derivada em y)
    Iu = filter2(ku, I2, 'same');
    Iv = filter2(kv, I2, 'same');


    %==========================================================================
    % ETAPA 3: MAGNITUDE E DIREÇÃO DO GRADIENTE
    %==========================================================================
    % Objetivo: Determinar a intensidade e orientação das bordas
    % Método: Cálculo vetorial dos gradientes
    %--------------------------------------------------------------------------

    % Cálculo da magnitude do gradiente (intensidade da borda)
    % M = sqrt(Gx² + Gy²)
    % Representa a força da mudança de intensidade em cada pixel
    M = sqrt(Iu.^2 + Iv.^2);

    % Cálculo da direção do gradiente (orientação da borda)
    % p = arctan(Gy/Gx) convertido para graus
    % atan2d: arctangente de dois argumentos, retorna ângulo em graus [-180, 180]
    % A direção do gradiente é perpendicular à direção da borda
    p = atan2d(Iv, Iu);

    % Inicialização da matriz de gradientes não-máximos
    Gn = zeros(size(I2));


    %==========================================================================
    % ETAPA 4: SUPRESSÃO NÃO-MÁXIMA
    %==========================================================================
    % Objetivo: Afinar as bordas mantendo apenas os máximos locais
    % Método: Comparação com pixels vizinhos na direção do gradiente
    % Resultado: Bordas de 1 pixel de espessura
    %--------------------------------------------------------------------------

    [M1, N, l] = size(I);  % Dimensões da imagem

    % Iteração sobre todos os pixels (exceto bordas da imagem)
    for j = 2:M1-1
        for i = 2:N-1

            % Quantização da direção do gradiente em 8 setores (45° cada)
            % Para cada setor, compara o pixel atual com seus vizinhos
            % na direção do gradiente

            % SETOR 1: Direção Horizontal (0° ± 22.5°)
            % Bordas verticais - compara com pixels à esquerda e direita
            if (p(j,i) > -22.5 && p(j,i) < 22.5)
                p_baixo = M(j, i+1);  % Vizinho à direita
                p_cima = M(j, i-1);   % Vizinho à esquerda

            % SETOR 2: Direção Diagonal NE (-45° ± 22.5°)
            % Compara com pixels na diagonal nordeste-sudoeste
            elseif (p(j,i) > -67.5 && p(j,i) < -22.5)
                p_baixo = M(j-1, i+1);  % Vizinho superior-direito
                p_cima = M(j+1, i-1);   % Vizinho inferior-esquerdo

            % SETOR 3: Direção Vertical (-90° ± 22.5°)
            % Bordas horizontais - compara com pixels acima e abaixo
            elseif (p(j,i) > -112.5 && p(j,i) < -67.5)
                p_baixo = M(j-1, i);  % Vizinho superior
                p_cima = M(j+1, i);   % Vizinho inferior

            % SETOR 4: Direção Diagonal NW (-135° ± 22.5°)
            % Compara com pixels na diagonal noroeste-sudeste
            elseif (p(j,i) > -157.5 && p(j,i) < -112.5)
                p_baixo = M(j+1, i+1);  % Vizinho inferior-direito
                p_cima = M(j-1, i-1);   % Vizinho superior-esquerdo

            % SETOR 5: Direção Horizontal (180° ± 22.5°)
            % Equivalente ao setor 1, mas do lado oposto
            elseif ((p(j,i) > 180 && p(j,i) > -157.5) || (p(j,i) > 157.5 && p(j,i) < 180))
                p_baixo = M(j, i-1);  % Vizinho à esquerda
                p_cima = M(j, i+1);   % Vizinho à direita

            % SETOR 6: Direção Diagonal SE (135° ± 22.5°)
            % Compara com pixels na diagonal sudeste-noroeste
            elseif (p(j,i) > 112.5 && p(j,i) < 157.5)
                p_baixo = M(j+1, i-1);  % Vizinho inferior-esquerdo
                p_cima = M(j-1, i+1);   % Vizinho superior-direito

            % SETOR 7: Direção Vertical (90° ± 22.5°)
            % Equivalente ao setor 3
            elseif (p(j,i) > 67.5 && p(j,i) < 112.5)
                p_baixo = M(j+1, i);  % Vizinho inferior
                p_cima = M(j-1, i);   % Vizinho superior

            % SETOR 8: Direção Diagonal SW (45° ± 22.5°)
            % Compara com pixels na diagonal sudoeste-nordeste
            else
                p_baixo = M(j-1, i-1);  % Vizinho superior-esquerdo
                p_cima = M(j+1, i+1);   % Vizinho inferior-direito
            end

            % Supressão não-máxima: mantém pixel apenas se for máximo local
            % Se M(j,i) é maior que ambos os vizinhos na direção do gradiente,
            % então é um máximo local e faz parte da borda
            if (M(j,i) > p_cima && M(j,i) > p_baixo)
                Gn(j,i) = M(j,i);  % Preserva o valor do gradiente
            % Caso contrário, o pixel é suprimido (permanece zero)
            end
        end
    end


    %==========================================================================
    % ETAPA 5: LIMIARIZAÇÃO COM HISTERESE
    %==========================================================================
    % Objetivo: Classificar bordas em fortes, fracas e não-bordas
    % Método: Dois limiares (alto e baixo) com propagação de conectividade
    % Vantagem: Reduz falsas bordas mantendo bordas contínuas
    %--------------------------------------------------------------------------

    % Detecção de bordas fortes (magnitude >= limiar alto)
    % Gnh = 1 onde Gn >= th, caso contrário Gnh = 0
    % Bordas fortes: alta confiança de serem bordas reais
    Gnh = (Gn >= th);

    % Detecção de bordas fracas (magnitude entre limiares)
    % Gnl = 1 onde tl <= Gn < th
    % Bordas fracas: potenciais bordas que precisam de validação
    Gnl = (Gn >= tl);      % Todos os pixels >= limiar baixo
    Gnl = Gnl - Gnh;       % Remove bordas fortes, mantém apenas fracas

    % Propagação de conectividade (Edge Tracking by Hysteresis)
    % Bordas fracas são mantidas apenas se conectadas a bordas fortes
    % Isso garante continuidade das bordas e elimina ruído
    [M1, N, l] = size(Gnh);

    % NOTA: O código abaixo tem um bug - deveria verificar Gnh(u,v)==1
    % para propagar conectividade das bordas fortes às fracas
    % Implementação atual não realiza propagação adequada
    for j = 2:M1-1
        for i = 2:N-1
            % Itera sobre vizinhança 3x3 do pixel atual
            % BUG: usa j-1:j+1 para ambos os loops (deveria ser i-1:i+1 no segundo)
            for u = j-1:j+1
                for v = j-1:j+1
                    % Verifica se há borda fraca no vizinho
                    if (Gnl(u,v) == 1)
                        Gnl(u,v) = 1;  % Mantém borda fraca (redundante)
                    else
                        Gnl(u,v) = 0;  % Remove não-borda (redundante)
                    end
                end
            end
        end
    end

    %==========================================================================
    % COMBINAÇÃO FINAL
    %==========================================================================
    % Combina bordas fortes e fracas validadas
    % Resultado: imagem binária com todas as bordas detectadas
    %--------------------------------------------------------------------------

    % Imagem final de bordas
    % Ib = 1 onde há borda (forte ou fraca validada)
    % Ib = 0 nos demais pixels
    Ib = Gnh + Gnl;

end


%==============================================================================
% NOTAS TÉCNICAS E MELHORIAS POSSÍVEIS
%==============================================================================
%
% 1. CORREÇÃO DE BUG NA HISTERESE:
%    O loop de propagação de histerese (linhas 93-103) contém um erro:
%    - Loop interno usa 'j-1:j+1' em vez de 'i-1:i+1'
%    - Não verifica conectividade com bordas fortes (Gnh)
%
%    Correção sugerida:
%    for j = 2:M1-1
%        for i = 2:N-1
%            if Gnh(j,i) == 1  % Se é borda forte
%                for u = j-1:j+1
%                    for v = i-1:i+1  % CORRIGIDO
%                        if Gnl(u,v) == 1  % Se vizinho é borda fraca
%                            Gnh(u,v) = 1;  % Promove a borda forte
%                        end
%                    end
%                end
%            end
%        end
%    end
%
% 2. OTIMIZAÇÕES:
%    - Usar operações vetorizadas em vez de loops (mais rápido em MATLAB)
%    - Implementar interpolação bilinear na supressão não-máxima
%    - Usar implementação recursiva ou baseada em fila para histerese
%
% 3. VALIDAÇÃO DE ENTRADA:
%    - Verificar se w é ímpar e positivo
%    - Verificar se th > tl
%    - Converter imagens coloridas para escala de cinza
%
% 4. COMPLEXIDADE COMPUTACIONAL:
%    - Suavização Gaussiana: O(n*w²) onde n = número de pixels
%    - Gradientes: O(n)
%    - Supressão não-máxima: O(n)
%    - Histerese: O(n) no pior caso
%    - Total: O(n*w²) dominado pela convolução Gaussiana
%
%==============================================================================
