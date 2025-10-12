module reg_bank (
    input  logic        clk,
    input  logic        n_rst,
    input  logic        enable,
    input  logic        add,
    input  logic        lwi,
    input  logic signed [7:0] wave_data ,
    input  logic signed [7:0] sum_acc   ,
    input  logic signed [7:0] product   ,
    output logic signed [7:0] reg_bank [0:1]
);
    
    always_ff @(posedge(clk) or negedge(n_rst)) begin
        if (!n_rst) begin
            reg_bank[1] <=  8'd0    ;
            reg_bank[0] <=  8'd0    ;
        end
        else begin
            reg_bank[0] <=  lwi             ?
                            wave_data       :
                            product         ;

            if (enable) begin
                reg_bank[1]  <= add             ?
                                sum_acc         :
                                reg_bank[1]     ;
            end
            else reg_bank[1] <= 8'b0            ;
        end
    end

endmodule