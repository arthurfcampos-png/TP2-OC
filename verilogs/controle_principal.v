module controle_principal (
    input  wire [6:0] codigo_op,
    output reg        origem_ula,
    output reg        para_reg,
    output reg        habilita_escrita_reg,
    output reg        habilita_leitura_mem,
    output reg        habilita_escrita_mem,
    output reg        branch_neq,
    output reg  [1:0] alu_op,
    output reg        acesso_byte,
    output reg  [1:0] selecao_formato
);

    parameter ALU_OP_CARGA  = 2'b00;
    parameter ALU_OP_DESVIO = 2'b01;
    parameter ALU_OP_RTIPO  = 2'b10;
    parameter ALU_OP_IARITH = 2'b11;

    localparam CODIGO_LB     = 7'b0000011;
    localparam CODIGO_SB     = 7'b0100011;
    localparam CODIGO_RTIPO  = 7'b0110011;
    localparam CODIGO_ORI    = 7'b0010011;
    localparam CODIGO_BNE    = 7'b1100011;

    always @(*) begin
        case (codigo_op)
            CODIGO_LB: begin
                origem_ula = 1'b1;
                para_reg = 1'b1;
                habilita_escrita_reg = 1'b1;
                habilita_leitura_mem = 1'b1;
                habilita_escrita_mem = 1'b0;
                branch_neq = 1'b0;
                alu_op = ALU_OP_CARGA;
                acesso_byte = 1'b1;
                selecao_formato = 2'b00;
            end

            CODIGO_SB: begin
                origem_ula = 1'b1;
                para_reg = 1'b0;
                habilita_escrita_reg = 1'b0;
                habilita_leitura_mem = 1'b0;
                habilita_escrita_mem = 1'b1;
                branch_neq = 1'b0;
                alu_op = ALU_OP_CARGA;
                acesso_byte = 1'b1;
                selecao_formato = 2'b01;
            end

            CODIGO_RTIPO: begin
                origem_ula = 1'b0;
                para_reg = 1'b0;
                habilita_escrita_reg = 1'b1;
                habilita_leitura_mem = 1'b0;
                habilita_escrita_mem = 1'b0;
                branch_neq = 1'b0;
                alu_op = ALU_OP_RTIPO;
                acesso_byte = 1'b0;
                selecao_formato = 2'b11;
            end

            CODIGO_ORI: begin
                origem_ula = 1'b1;
                para_reg = 1'b0;
                habilita_escrita_reg = 1'b1;
                habilita_leitura_mem = 1'b0;
                habilita_escrita_mem = 1'b0;
                branch_neq = 1'b0;
                alu_op = ALU_OP_IARITH;
                acesso_byte = 1'b0;
                selecao_formato = 2'b00;
            end

            CODIGO_BNE: begin
                origem_ula = 1'b0;
                para_reg = 1'b0;
                habilita_escrita_reg = 1'b0;
                habilita_leitura_mem = 1'b0;
                habilita_escrita_mem = 1'b0;
                branch_neq = 1'b1;
                alu_op = ALU_OP_DESVIO;
                acesso_byte = 1'b0;
                selecao_formato = 2'b10;
            end

            default: begin
                origem_ula = 1'b0;
                para_reg = 1'b0;
                habilita_escrita_reg = 1'b0;
                habilita_leitura_mem = 1'b0;
                habilita_escrita_mem = 1'b0;
                branch_neq = 1'b0;
                alu_op = ALU_OP_CARGA;
                acesso_byte = 1'b0;
                selecao_formato = 2'b11;
            end
        endcase
    end

endmodule
