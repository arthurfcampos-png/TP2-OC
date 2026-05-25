module controle_ula (
    input  wire [1:0] alu_op,
    input  wire [2:0] func3,
    input  wire       inst30,
    output reg  [3:0] controle_ula
);

    parameter ULA_SOMA = 4'b0000;
    parameter ULA_SUB  = 4'b0001;
    parameter ULA_AND  = 4'b0010;
    parameter ULA_OR   = 4'b0011;
    parameter ULA_SLL  = 4'b0100;

    localparam ALU_OP_CARGA  = 2'b00;
    localparam ALU_OP_DESVIO = 2'b01;
    localparam ALU_OP_RTIPO  = 2'b10;
    localparam ALU_OP_IARITH = 2'b11;

    always @(*) begin
        case (alu_op)
            ALU_OP_CARGA: begin
                controle_ula = ULA_SOMA;
            end

            ALU_OP_DESVIO: begin
                controle_ula = ULA_SUB;
            end

            ALU_OP_RTIPO: begin
                case (func3)
                    3'b000: begin
                        controle_ula = (inst30 == 1'b0) ? ULA_SOMA : ULA_SUB;
                    end

                    3'b111: begin
                        controle_ula = ULA_AND;
                    end

                    3'b001: begin
                        controle_ula = ULA_SLL;
                    end

                    default: begin
                        controle_ula = ULA_SOMA;
                    end
                endcase
            end

            ALU_OP_IARITH: begin
                case (func3)
                    3'b110: begin
                        controle_ula = ULA_OR;
                    end

                    default: begin
                        controle_ula = ULA_SOMA;
                    end
                endcase
            end

            default: begin
                controle_ula = ULA_SOMA;
            end
        endcase
    end

endmodule
