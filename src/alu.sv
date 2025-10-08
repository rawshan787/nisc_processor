module alu (
    input  logic        lwi,
    input  logic        add,
    input  logic        muli,
    input  logic signed [6:0] imm,
    input  logic [7:0]  switches,
    input  logic signed [7:0] reg_bank [0:1],
    output logic signed [7:0] alu_result
);
    logic signed [15:0] product;
    logic signed [7:0]  operand_1;
    logic signed [7:0]  operand_2;
    
    assign operand_1 = lwi 
                     ? switches
                     : reg_bank[add];
                     
    assign operand_2 = add 
                     ? reg_bank[0]
                     : {imm[6], imm};  // Sign extension
                     
    assign product = operand_1 * operand_2;
    
    assign alu_result = muli
                      ? product[14:7]
                      : operand_1 + operand_2;
endmodule