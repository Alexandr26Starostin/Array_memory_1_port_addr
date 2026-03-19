`define FPGA

`ifdef FPGA
`timescale 1ns / 1ps
`endif

module array_memory_1_port_addr #(
    parameter DATA_SIZE = 2,
    parameter DEPTH     = 2**ADDR_SIZE,  //4
    parameter ADDR_SIZE = 2
)(
    input                    clk_i,
    input                    write_enable_i,  //write_enable_i == 1  => write data by addr (synchronously with  posedge clk_i)
                                              //write_enable_i == 0  => read  data by addr (combinationally)
    input  [ADDR_SIZE -1 :0] addr_i,
    input  [DATA_SIZE -1 :0] write_data_i,

    `ifdef FPGA
    output [DEPTH * DATA_SIZE -1 :0] position_for_print_mem_i,  // [7: 0]
    `endif

    output [DATA_SIZE -1 :0] read_data_o
);

reg [DEPTH -1 :0][DATA_SIZE -1 :0] mem;

always @(posedge clk_i) begin
    if (write_enable_i) begin 
        mem[addr_i] <= write_data_i;
    end
    `ifdef FPGA 
    #1000;
    `endif
end

assign read_data_o = write_enable_i ? '0 : mem[addr_i];

`ifdef FPGA
assign position_for_print_mem_i = (DEPTH * DATA_SIZE)'(mem);
`endif

endmodule
