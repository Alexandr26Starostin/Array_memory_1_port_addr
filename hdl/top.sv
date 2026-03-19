`define FPGA

module top #(
    parameter DATA_SIZE = 2,
    parameter ADDR_SIZE = 2,
    parameter DEPTH     = 2 ** ADDR_SIZE,   //4
    parameter COUNT_SW  = 16,  //                        i == 0                  => led [0] = write_enable_i
                               //1                    <= i <= DATA_SIZE - 1 + 1
                               //1                    <= i <= DATA_SIZE          => led[i] - write_data_i
                               //COUNT_SW - ADDR_SIZE <= i <= COUNT_SW - 1       => led[i] - addr_i

    parameter COUNT_LED = 16    //0                     <= i <= DATA_SIZE * DEPTH - 1  => led[i] - all memory
                                //COUNT_LED - DATA_SIZE <= i <= COUNT_LED         - 1  => led[i] - read_data_o
                                //                                                                 (we read this from memory)
)(
    input  [COUNT_SW - 1 :0]  sw,
    input                     btnC,
    output [COUNT_LED - 1 :0] led     
);

wire                   write_enable;
wire [ADDR_SIZE - 1:0] addr;
wire [DATA_SIZE - 1:0] write_data;
wire [DATA_SIZE - 1:0] read_data;

assign write_enable = sw [0];
assign addr         = sw [COUNT_SW  - 1 :COUNT_SW  - ADDR_SIZE];  //15:14
assign write_data   = sw [DATA_SIZE     :                    1];  // 2:1
assign read_data    = led[COUNT_LED - 1 :COUNT_LED - DATA_SIZE];  //15:14

array_memory_1_port_addr #(
    .DATA_SIZE (DATA_SIZE),
    .ADDR_SIZE (ADDR_SIZE)
    //.COUNT_LED (COUNT_LED)
) array_mem_inst_1_port_addr (
    .clk_i                    (btnC),
    .write_enable_i           (write_enable),
    .addr_i                   (addr),
    .write_data_i             (write_data),

    `ifdef FPGA
    .position_for_print_mem_i (led [DEPTH * DATA_SIZE -1 :0]),
    `endif

    .read_data_o              (read_data)
);

endmodule
