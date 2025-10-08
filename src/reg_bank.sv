module reg_bank (
    input  logic        clk,
    input  logic        n_rst,
    input  logic        enable,
    input  logic [3:0]  prog_addr,
    input  logic        add,
    input  logic        lwi,
    input  logic signed [7:0] wave_data,
    input  logic signed [7:0] alu_result,
    output logic signed [7:0] reg_bank [0:1]
);
    always_ff @(posedge(clk) or negedge(n_rst)) begin
        if (!n_rst) begin
            reg_bank[0] <= 8'b0;
            reg_bank[1] <= 8'b0;
        end
        else begin
            if (!(prog_addr==15)) begin
                reg_bank[add] <= lwi 
                              ? wave_data
                              : alu_result;
            end
            else if (!enable) begin
                reg_bank[0] <= 8'b0;
                reg_bank[1] <= 8'b0;
            end
        end
    end
endmodule