import sys

mapa_instrucoes = {
    'add': {'tipo': 'R', 'funct3': '000', 'funct7': '0000000', 'opcode': '0110011'},
    'sub': {'tipo': 'R', 'funct3': '000', 'funct7': '0100000', 'opcode': '0110011'},
    'and': {'tipo': 'R', 'funct3': '111', 'funct7': '0000000', 'opcode': '0110011'},
    'or':  {'tipo': 'R', 'funct3': '110', 'funct7': '0000000', 'opcode': '0110011'},
    'xor': {'tipo': 'R', 'funct3': '100', 'funct7': '0000000', 'opcode': '0110011'},
    'sll': {'tipo': 'R', 'funct3': '001', 'funct7': '0000000', 'opcode': '0110011'},
    'srl': {'tipo': 'R', 'funct3': '101', 'funct7': '0000000', 'opcode': '0110011'},

    'addi': {'tipo': 'I', 'funct3': '000', 'opcode': '0010011'},
    'andi': {'tipo': 'I', 'funct3': '111', 'opcode': '0010011'},
    'ori':  {'tipo': 'I', 'funct3': '110', 'opcode': '0010011'},
    
    'lb':   {'tipo': 'I', 'funct3': '000', 'opcode': '0000011'},
    'lh':   {'tipo': 'I', 'funct3': '001', 'opcode': '0000011'},
    'lw':   {'tipo': 'I', 'funct3': '010', 'opcode': '0000011'},

    'sb':   {'tipo': 'S', 'funct3': '000', 'opcode': '0100011'},
    'sh':   {'tipo': 'S', 'funct3': '001', 'opcode': '0100011'},
    'sw':   {'tipo': 'S', 'funct3': '010', 'opcode': '0100011'},

    'beq':  {'tipo': 'B', 'funct3': '000', 'opcode': '1100011'},
    'bne':  {'tipo': 'B', 'funct3': '001', 'opcode': '1100011'}
}

def registrador_para_binario(registrador):
    return format(int(registrador[1:]), '05b')

def imediato_para_binario(imediato, bits=12):
    numero = imediato if isinstance(imediato, int) else int(imediato, 0)
    return format(numero & ((1 << bits)-1), f'0{bits}b')

def montador(instrucao, rotulos, endereco_atual):
    instrucao = instrucao.replace(',', ' ').replace('(', ' ').replace(')', ' ')
    partes = instrucao.split()

    if not partes: return 'Erro'
    
    tipo_instrucao = partes[0]

    # pseudo-instruções
    if tipo_instrucao == 'mv':
        tipo_instrucao, partes = 'add', ['add', partes[1], partes[2], 'x0']
    elif tipo_instrucao == 'li':
        tipo_instrucao, partes = 'ori', ['ori', partes[1], 'x0', partes[2]]
    elif tipo_instrucao == 'bnez':
        tipo_instrucao, partes = 'bne', ['bne', partes[1], 'x0', partes[2]]

    if tipo_instrucao not in mapa_instrucoes:
        return 'Instrução não mapeada'
    
    dados = mapa_instrucoes[tipo_instrucao]

    if dados['tipo'] == 'R':
        rd, rs1, rs2 = registrador_para_binario(partes[1]), registrador_para_binario(partes[2]), registrador_para_binario(partes[3])
        return f"{dados['funct7']}{rs2}{rs1}{dados['funct3']}{rd}{dados['opcode']}"

    elif dados['tipo'] == 'S':
        rs2, rs1 = registrador_para_binario(partes[1]), registrador_para_binario(partes[3])
        imm_bin = imediato_para_binario(partes[2], 12) 
        return f"{imm_bin[0:7]}{rs2}{rs1}{dados['funct3']}{imm_bin[7:12]}{dados['opcode']}"

    elif dados['tipo'] == 'I':
        rd = registrador_para_binario(partes[1])
        if tipo_instrucao in ['lb', 'lh', 'lw']:
            imm_bin, rs1 = imediato_para_binario(partes[2]), registrador_para_binario(partes[3])
        else:
            rs1, imm_bin = registrador_para_binario(partes[2]), imediato_para_binario(partes[3])
        return f"{imm_bin}{rs1}{dados['funct3']}{rd}{dados['opcode']}"

    elif dados['tipo'] == 'B':
        rs1, rs2 = registrador_para_binario(partes[1]), registrador_para_binario(partes[2])
        destino = partes[3]
        
        # calculo de offset do branch
        imediato_desvio = rotulos[destino] - endereco_atual if destino in rotulos else int(destino, 0)
        imm_bin = imediato_para_binario(imediato_desvio, 13)
        return f"{imm_bin[0]}{imm_bin[2:8]}{rs2}{rs1}{dados['funct3']}{imm_bin[8:12]}{imm_bin[1]}{dados['opcode']}"

    return 'Erro'

def main():
    if len(sys.argv) < 2:
        print('Erro. Chamada incorreta.')
        sys.exit(1)

    arquivo_entrada = sys.argv[1]
    arquivo_saida = sys.argv[3] if len(sys.argv) == 4 and sys.argv[2] == '-o' else None

    try:
        with open(arquivo_entrada, 'r', encoding='utf-8') as f:
            linhas = f.readlines()
    except FileNotFoundError:
        print('Arquivo não encontrado')
        sys.exit(1)

    instrucoes = []
    rotulos = {}
    endereco_atual = 0

    # passagem 1: tratar rotulos e limpar código
    for linha in linhas:
        linha_limpa = linha.split('#')[0].strip() # Remove comentários caso existam
        if not linha_limpa: continue

        if ':' in linha_limpa:
            nome_rotulo, restante = linha_limpa.split(':', 1)
            rotulos[nome_rotulo.strip()] = endereco_atual
            linha_limpa = restante.strip()
            if not linha_limpa: continue

        instrucoes.append((endereco_atual, linha_limpa))
        endereco_atual += 4

    resultados_hexa = []
    
    # passagem 2: gerar hexadecimal
    for endereco, linha_limpa in instrucoes:
        binario = montador(linha_limpa, rotulos, endereco)

        if len(binario) != 32:
            print(f'Erro: {binario} -> {linha_limpa}')
            sys.exit(1)

        # converte para hexadecimal estrito (padrão exigido pelo $readmemh do verilog)
        resultados_hexa.append(format(int(binario, 2), '08X'))

    if arquivo_saida:
        with open(arquivo_saida, 'w', encoding='utf-8') as f:
            for res in resultados_hexa:
                f.write(res + '\n')
    else:
        for res in resultados_hexa:
            print(res)

if __name__ == '__main__':
    main()