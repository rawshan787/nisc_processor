module prog_mem (
    input  logic [3:0]  prog_addr,
    output logic [8:0]  prog_instr
);
    logic [8:0] prog_mem[0:11];
    
    initial $readmemb("C:/Users/rawsh/university/EE_Y5/ELEC6234_Embedded/cw/code/project_v6/algo/prog.binary", prog_mem);
    
    assign prog_instr = prog_mem[prog_addr] ;
endmodule