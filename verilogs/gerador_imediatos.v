module gerador_imediatos (
    input  wire [31:0] instrucao,
    input  wire [1:0]  selecao_formato,
    output reg  [31:0] imediato
);

    localparam FORMATO_I = 2'b00;
    localparam FORMATO_S = 2'b01;
    localparam FORMATO_B = 2'b10;
    localparam FORMATO_RESERVADO = 2'b11;

    always @(*) begin
        case (selecao_formato)
            FORMATO_I: begin
                imediato = {{20{instrucao[31]}}, instrucao[31:20]};
            end

            FORMATO_S: begin
                imediato = {{20{instrucao[31]}}, instrucao[31:25], instrucao[11:7]};
            end

            FORMATO_B: begin
                imediato = {
                    {19{instrucao[31]}},
                    instrucao[31],
                    instrucao[7],
                    instrucao[30:25],
                    instrucao[11:8],
                    1'b0
                };
            end

            FORMATO_RESERVADO: begin
                imediato = 32'b0;
            end

            default: begin
                imediato = 32'b0;
            end
        endcase
    end

endmodule
