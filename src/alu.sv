module alu (
    input  logic signed [6:0]   imm             ,
    input  logic        [7:0]   switches        ,
    input  logic signed [7:0]   reg_bank [0:1]  ,
    output logic signed [15:0]  product         ,
    output logic signed [7:0]   sum_acc         ,
    output logic        [7:0]   sum_index       
);

    assign  product     =   reg_bank[0] * $signed({imm[6],imm});
    assign  sum_acc     =   reg_bank[1] + reg_bank[0]   ;
    assign  sum_index   =   switches    + {imm[6],imm}  ;

endmodule