module ula (
    input  wire [31:0] operando_a,
    input  wire [31:0] operando_b,
    input  wire [3:0]  controle_ula,
    output reg  [31:0] resultado,
    output wire        flag_zero
);

    parameter ULA_SOMA = 4'b0000;
    parameter ULA_SUB  = 4'b0001;
    parameter ULA_AND  = 4'b0010;
    parameter ULA_OR   = 4'b0011;
    parameter ULA_SLL  = 4'b0100;

    always @(*) begin
        case (controle_ula)
            ULA_SOMA: begin
                resultado = operando_a + operando_b;
            end

            ULA_SUB: begin
                resultado = operando_a - operando_b;
            end

            ULA_AND: begin
                resultado = operando_a & operando_b;
            end

            ULA_OR: begin
                resultado = operando_a | operando_b;
            end

            ULA_SLL: begin
                resultado = operando_a << operando_b[4:0];
            end

            default: begin
                resultado = 32'b0;
            end
        endcase
    end

    assign flag_zero = (resultado == 32'b0) ? 1'b1 : 1'b0;

endmodule
