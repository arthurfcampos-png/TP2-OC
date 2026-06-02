module banco_registradores (
    input  wire        clk,
    input  wire        rst,               
    input  wire [4:0]  endereco_leitura_a,
    input  wire [4:0]  endereco_leitura_b,
    input  wire [4:0]  endereco_escrita,
    input  wire [31:0] dado_escrita,
    input  wire        habilita_escrita,
    output wire [31:0] dado_saida_a,
    output wire [31:0] dado_saida_b,
    output wire [31:0] debug_reg_out       
);

    reg [31:0] banco [0:31];

    initial begin
        $readmemh("entradas/registradores_iniciais.txt", banco);
    end

    assign dado_saida_a = (endereco_leitura_a == 5'd0) ? 32'b0 : banco[endereco_leitura_a];
    assign dado_saida_b = (endereco_leitura_b == 5'd0) ? 32'b0 : banco[endereco_leitura_b];

    assign debug_reg_out = banco[1];

    always @(posedge clk) begin
        if ((habilita_escrita == 1'b1) && (endereco_escrita != 5'd0)) begin
            banco[endereco_escrita] <= dado_escrita;
        end
    end

endmodule