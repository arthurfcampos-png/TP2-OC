module banco_registradores (
    input  wire        clk,
    input  wire        rst,
    input  wire [4:0]  endereco_leitura_a,
    input  wire [4:0]  endereco_leitura_b,
    input  wire [4:0]  endereco_escrita,
    input  wire [31:0] dado_escrita,
    input  wire        habilita_escrita,
    output wire [31:0] dado_saida_a,
    output wire [31:0] dado_saida_b
);

    reg [31:0] banco [0:31] /* synthesis ram_init_file = "../testes/registradores_iniciais.txt" */;
    integer indice;

    initial begin
        $readmemh("../testes/registradores_iniciais.txt", banco);
    end

    assign dado_saida_a = (endereco_leitura_a == 5'd0) ? 32'b0 : banco[endereco_leitura_a];
    assign dado_saida_b = (endereco_leitura_b == 5'd0) ? 32'b0 : banco[endereco_leitura_b];

    always @(posedge clk) begin
        if (rst == 1'b1) begin
            for (indice = 0; indice < 32; indice = indice + 1) begin
                banco[indice] <= 32'b0;
            end
        end else if ((habilita_escrita == 1'b1) && (endereco_escrita != 5'd0)) begin
            banco[endereco_escrita] <= dado_escrita;
        end
    end

endmodule
