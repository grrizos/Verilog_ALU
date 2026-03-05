module ALU (input [31:0] op1, input [31:0] op2, input [3:0] alu_op,
            output reg zero, output reg [31:0] result, output reg ovf);

parameter[3:0] ALUOP_AND = 4'b1000;
parameter[3:0] ALUOP_OR = 4'b1001;
parameter[3:0] ALUOP_NOR = 4'b1010;
parameter[3:0] ALUOP_NAND = 4'b1011;
parameter[3:0] ALUOP_XOR = 4'b1100;
parameter[3:0] ALUOP_SADD = 4'b0100;    // signed add
parameter[3:0] ALUOP_SSUB = 4'b0101;    // signed subtract
parameter[3:0] ALUOP_SMUL = 4'b0110;
parameter[3:0] ALUOP_LSR = 4'b0000;
parameter[3:0] ALUOP_LSL = 4'b0001;
parameter[3:0] ALUOP_NSR = 4'b0010;     // numerical shift right 
parameter[3:0] ALUOP_NSL = 4'b0011;     // numerical shift left
reg [63:0] temp_mul;

always @(*) begin
    // Αρχικοποίηση για να αποφύγουμε latches
    result = 32'b0;
    ovf = 1'b0;
    zero = 1'b0;

    case (alu_op)
    ALUOP_AND  : result = op1 & op2;
    ALUOP_OR   : result = op1 | op2;
    ALUOP_NOR  : result = ~(op1 | op2);
    ALUOP_NAND : result = ~(op1 & op2);
    ALUOP_XOR  : result = op1 ^ op2;
    ALUOP_SADD : result = $signed(op1) + $signed(op2);
    ALUOP_SSUB : result = $signed(op1) - $signed(op2);
    ALUOP_LSR  : result = op1 >> op2;
    ALUOP_LSL  : result = op1 << op2;
    ALUOP_NSR  : result = $signed(op1) >>> op2;
    ALUOP_NSL  : result = $signed(op1) <<< op2;
    // case for smul to check for overflow
    ALUOP_SMUL : begin
    temp_mul = $signed(op1) * $signed(op2);
    result = temp_mul[31:0];
    // Αν το temp_mul δεν χωράει στα 32 bits, τότε ovf = 1
    if (temp_mul != $signed(temp_mul[31:0])) 
        ovf = 1'b1;
    end

    default: result = 32'b0; // be secure for latch

    endcase

    if (result == 32'b0)
        zero = 1'b1;

    if (alu_op == ALUOP_SADD && 
        ((($signed(op1) > 0 && $signed(op2) > 0) && $signed(result) < 0) 
        | 
        (($signed(op1) < 0 && $signed(op2) < 0) && $signed(result) > 0))
    )
        ovf = 1'b1;
    if (alu_op == ALUOP_SSUB && 
        ((($signed(op1) > 0 && $signed(op2) < 0) && $signed(result) < 0) 
        | 
        (($signed(op1) < 0 && $signed(op2) > 0) && $signed(result) > 0))
    )
        ovf = 1'b1;

end


endmodule