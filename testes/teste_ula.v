`timescale 1ns/1ps

module teste_ula;

    localparam ULA_SOMA = 4'b0000;
    localparam ULA_SUB  = 4'b0001;
    localparam ULA_AND  = 4'b0010;
    localparam ULA_OR   = 4'b0011;
    localparam ULA_SLL  = 4'b0100;

    reg  [31:0] operando_a;
    reg  [31:0] operando_b;
    reg  [3:0]  controle_ula;
    wire [31:0] resultado;
    wire        flag_zero;
    integer falhas;

    ula unidade_teste (
        .operando_a(operando_a),
        .operando_b(operando_b),
        .controle_ula(controle_ula),
        .resultado(resultado),
        .flag_zero(flag_zero)
    );

    task verifica_resultado;
        input [31:0] valor_esperado;
        input        zero_esperado;
        input [255:0] nome_teste;
        begin
            #1;
            if ((resultado !== valor_esperado) || (flag_zero !== zero_esperado)) begin
                $display(
                    "ERRO %0s: resultado esperado=%h obtido=%h zero esperado=%b obtido=%b",
                    nome_teste,
                    valor_esperado,
                    resultado,
                    zero_esperado,
                    flag_zero
                );
                falhas = falhas + 1;
            end
        end
    endtask

    initial begin
        falhas = 0;

        operando_a = 32'h00000005;
        operando_b = 32'h00000007;
        controle_ula = ULA_SOMA;
        verifica_resultado(32'h0000000C, 1'b0, "soma");

        operando_a = 32'h0000002A;
        operando_b = 32'h0000002A;
        controle_ula = ULA_SUB;
        verifica_resultado(32'h00000000, 1'b1, "subtracao igual");

        operando_a = 32'h00000005;
        operando_b = 32'h00000006;
        controle_ula = ULA_SUB;
        verifica_resultado(32'hFFFFFFFF, 1'b0, "subtracao diferente");

        operando_a = 32'hF0F00000;
        operando_b = 32'h0FF00FF0;
        controle_ula = ULA_AND;
        verifica_resultado(32'h00F00000, 1'b0, "and");

        operando_a = 32'h000000F0;
        operando_b = 32'h00000F00;
        controle_ula = ULA_OR;
        verifica_resultado(32'h00000FF0, 1'b0, "or");

        operando_a = 32'h00000001;
        operando_b = 32'h00000021;
        controle_ula = ULA_SLL;
        verifica_resultado(32'h00000002, 1'b0, "sll usa cinco bits baixos");

        operando_a = 32'h12345678;
        operando_b = 32'h87654321;
        controle_ula = 4'b1111;
        verifica_resultado(32'h00000000, 1'b1, "controle desconhecido");

        if (falhas != 0) begin
            $display("FALHAS: %0d", falhas);
            $finish;
        end

        $display("TESTE ULA OK");
        $finish;
    end

endmodule
