module memoria_dados (
    input  wire        clk,
    input  wire [31:0] endereco,
    input  wire [31:0] dado_escrita,
    input  wire        habilita_escrita,
    input  wire        acesso_byte,
    output reg  [31:0] dado_leitura
);

    reg [7:0] mem_bytes [0:511];
    wire [8:0] endereco_byte;

    assign endereco_byte = endereco[8:0];

    initial begin
        $readmemh("../testes/memoria_inicial.txt", mem_bytes);
    end

    always @(posedge clk) begin
        if (habilita_escrita == 1'b1) begin
            if (acesso_byte == 1'b0) begin
                mem_bytes[endereco_byte + 9'd0] <= dado_escrita[7:0];
                mem_bytes[endereco_byte + 9'd1] <= dado_escrita[15:8];
                mem_bytes[endereco_byte + 9'd2] <= dado_escrita[23:16];
                mem_bytes[endereco_byte + 9'd3] <= dado_escrita[31:24];
            end else begin
                mem_bytes[endereco_byte] <= dado_escrita[7:0];
            end
        end
    end

    always @(*) begin
        if (acesso_byte == 1'b0) begin
            dado_leitura = {
                mem_bytes[endereco_byte + 9'd3],
                mem_bytes[endereco_byte + 9'd2],
                mem_bytes[endereco_byte + 9'd1],
                mem_bytes[endereco_byte + 9'd0]
            };
        end else begin
            dado_leitura = {{24{mem_bytes[endereco_byte][7]}}, mem_bytes[endereco_byte]};
        end
    end

endmodule
