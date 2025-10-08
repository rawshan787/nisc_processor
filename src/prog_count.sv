module prog_count (
    input  logic        clk,
    input  logic        n_rst,
    input  logic        enable,
    output logic [3:0]  prog_addr
);
    always_ff @(posedge(clk) or negedge(n_rst)) begin
        if (!n_rst) begin
            prog_addr <= 4'b0;
        end
        else begin
            if (enable) begin
                prog_addr <=    (prog_addr == 4'b1111)  ? 
                                4'b0000                 : 
                                prog_addr + 4'b0001     ;
            end
        end
    end
endmodule