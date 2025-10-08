module data_mem (
    input  logic        [7:0] addr,
    output logic signed [7:0] wave_data
);
    logic signed [7:0] data_mem[0:255];
    
    initial $readmemh("C:/Users/rawsh/university/EE_Y5/ELEC6234_Embedded/cw/code/project_v6/algo/noisy_waveform_wave.hex", data_mem);
    
    assign wave_data = data_mem[addr];
endmodule