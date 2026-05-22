module memoria_instrucoes (
    input  wire [31:0] endereco_pc,
    output wire [31:0] instrucao
);

    reg [31:0] rom_instrucoes [0:63];

    initial begin
        $readmemh("../testes/instrucoes.txt", rom_instrucoes);
    end

    assign instrucao = rom_instrucoes[endereco_pc[7:2]];

endmodule
