`timescale 1ns/1ps

module teste_gerador_imediatos;

    localparam FORMATO_I = 2'b00;
    localparam FORMATO_S = 2'b01;
    localparam FORMATO_B = 2'b10;
    localparam FORMATO_RESERVADO = 2'b11;

    reg  [31:0] instrucao;
    reg  [1:0]  selecao_formato;
    wire [31:0] imediato;
    integer falhas;

    gerador_imediatos unidade_teste (
        .instrucao(instrucao),
        .selecao_formato(selecao_formato),
        .imediato(imediato)
    );

    task verifica_imediato;
        input [31:0] valor_esperado;
        input [255:0] nome_teste;
        begin
            #1;
            if (imediato !== valor_esperado) begin
                $display("ERRO %0s: esperado=%h obtido=%h", nome_teste, valor_esperado, imediato);
                falhas = falhas + 1;
            end
        end
    endtask

    initial begin
        falhas = 0;

        instrucao = 32'h07F00000;
        selecao_formato = FORMATO_I;
        verifica_imediato(32'h0000007F, "I positivo");

        instrucao = 32'h80000000;
        selecao_formato = FORMATO_I;
        verifica_imediato(32'hFFFFF800, "I negativo com extensao de sinal");

        instrucao = 32'h06000F80;
        selecao_formato = FORMATO_S;
        verifica_imediato(32'h0000007F, "S positivo partido");

        instrucao = 32'hFE000800;
        selecao_formato = FORMATO_S;
        verifica_imediato(32'hFFFFFFF0, "S negativo partido");

        instrucao = 32'h00000800;
        selecao_formato = FORMATO_B;
        verifica_imediato(32'h00000010, "B positivo com bit zero implicito");

        instrucao = 32'hFE000E80;
        selecao_formato = FORMATO_B;
        verifica_imediato(32'hFFFFFFFC, "B negativo embaralhado");

        instrucao = 32'hFFFFFFFF;
        selecao_formato = FORMATO_RESERVADO;
        verifica_imediato(32'h00000000, "formato reservado");

        if (falhas != 0) begin
            $display("FALHAS: %0d", falhas);
            $finish;
        end

        $display("TESTE GERADOR IMEDIATOS OK");
        $finish;
    end

endmodule
