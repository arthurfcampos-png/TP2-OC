module caminho_dados (
    input wire clk,
    input wire rst
);

    reg [31:0] contador_programa;

    // PC e controle de fluxo
    wire [31:0] endereco_pc;
    wire [31:0] proximo_pc;
    wire [31:0] pc_mais_4;
    wire [31:0] alvo_desvio;
    wire        toma_desvio;

    // Instrucao e decodificacao
    wire [31:0] instrucao;

    // Sinais de controle
    wire        origem_ula;
    wire        para_reg;
    wire        habilita_escrita_reg;
    wire        habilita_leitura_mem;
    wire        habilita_escrita_mem;
    wire        branch_neq;
    wire        acesso_byte;
    wire [1:0]  alu_op;
    wire [1:0]  selecao_formato;

    // Banco de registradores
    wire [31:0] dado_saida_a;
    wire [31:0] dado_saida_b;

    // Imediato
    wire [31:0] imediato_estendido;

    // ULA
    wire [3:0]  controle_ula_fio;
    wire [31:0] resultado_ula;
    wire        flag_zero;

    // Memoria de dados
    wire [31:0] dado_leitura_mem;

    // MUXes
    wire [31:0] operando_b_ula;
    wire [31:0] dado_retorno_escrita;

    assign endereco_pc = contador_programa;
    assign pc_mais_4 = contador_programa + 32'd4;
    assign alvo_desvio = contador_programa + imediato_estendido;
    assign toma_desvio = branch_neq & ~flag_zero;
    assign proximo_pc = toma_desvio ? alvo_desvio : pc_mais_4;

    assign operando_b_ula = origem_ula ? imediato_estendido : dado_saida_b;
    assign dado_retorno_escrita = para_reg ? dado_leitura_mem : resultado_ula;

    always @(posedge clk) begin
        if (rst == 1'b1) begin
            contador_programa <= 32'b0;
        end else begin
            contador_programa <= proximo_pc;
        end
    end

    controle_principal ctrl_principal (
        .codigo_op(instrucao[6:0]),
        .origem_ula(origem_ula),
        .para_reg(para_reg),
        .habilita_escrita_reg(habilita_escrita_reg),
        .habilita_leitura_mem(habilita_leitura_mem),
        .habilita_escrita_mem(habilita_escrita_mem),
        .branch_neq(branch_neq),
        .alu_op(alu_op),
        .acesso_byte(acesso_byte),
        .selecao_formato(selecao_formato)
    );

    controle_ula ctrl_ula (
        .alu_op(alu_op),
        .func3(instrucao[14:12]),
        .inst30(instrucao[30]),
        .controle_ula(controle_ula_fio)
    );

    memoria_instrucoes mem_inst (
        .endereco_pc(endereco_pc),
        .instrucao(instrucao)
    );

    banco_registradores banco_reg (
        .clk(clk),
        .rst(rst),
        .endereco_leitura_a(instrucao[19:15]),
        .endereco_leitura_b(instrucao[24:20]),
        .endereco_escrita(instrucao[11:7]),
        .dado_escrita(dado_retorno_escrita),
        .habilita_escrita(habilita_escrita_reg),
        .dado_saida_a(dado_saida_a),
        .dado_saida_b(dado_saida_b)
    );

    gerador_imediatos gen_imediatos (
        .instrucao(instrucao),
        .selecao_formato(selecao_formato),
        .imediato(imediato_estendido)
    );

    ula ula_principal (
        .operando_a(dado_saida_a),
        .operando_b(operando_b_ula),
        .controle_ula(controle_ula_fio),
        .resultado(resultado_ula),
        .flag_zero(flag_zero)
    );

    memoria_dados mem_dados (
        .clk(clk),
        .endereco(resultado_ula),
        .dado_escrita(dado_saida_b),
        .habilita_escrita(habilita_escrita_mem),
        .acesso_byte(acesso_byte),
        .dado_leitura(dado_leitura_mem)
    );

endmodule
