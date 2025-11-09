module controller(
    input  signed [7:0] data_in,
    input        [3:0]  address_in,
    input               clk,
    input        [2:0]  opcode,
    input               mode,   
    input               wr,    
    input               reset,
    output [7:0]        A,
    output [7:0]        B
);
    reg signed [7:0] A;
    reg signed [7:0] B;
    wire signed [7:0] mem_out;
    wire signed [7:0] alu_out;
    reg  [1:0] state;

    memory RAM (
        .data_in    (data_in),
        .address_in (address_in),
        .wr         (wr),
        .clk        (clk),
        .reset      (reset),
        .data_out   (mem_out)
    );

    alu ALU (
        .a(A),
        .b(B),
        .opcode(opcode),
        .out(alu_out)
    );

    always @(posedge clk) begin
        if (mode) begin
            if(wr) begin
                A <= 0;
                B <= 0;
                state <= 0;
            end
        end 
        else begin
            if(~wr) begin
                case (state)
                    2'd0: begin
                        state <= 2'd1;
                    end
                    2'd1: begin
                        A <= mem_out;
                        state <= 2'd2;
                    end
                    2'd2: begin
                        B <= mem_out;
                        state <= 2'd0;
                    end
                endcase
            end
        end
    end
endmodule


module memory(
    input  signed [7:0] data_in,
    input        [3:0]  address_in,
    input               wr,
    input               clk,
    input               reset,
    output [7:0]        data_out
);
    reg signed [7:0] data_out;
    reg signed [7:0] RAM [0:15];
    integer i;
    always @(*) begin
        if (reset) begin
            for (i = 0; i < 16; i = i + 1)
                RAM[i] = 0;
            data_out = 0;
        end
    end
    always @(posedge clk) begin
        if(wr) begin
            RAM[address_in] <= data_in;
            data_out <= 0;
        end
        else begin
            data_out <= RAM[address_in];
        end
    end
endmodule

module alu(
    input  signed [7:0] a,
    input  signed [7:0] b,
    input        [2:0]  opcode,
    output        [7:0] out
);
    reg signed [7:0] out;
    always @(*) begin
        case (opcode)
            3'd0: out = a + b;         
            3'd1: out = a - b;       
            3'd2: out = a & b;          
            3'd3: out = a | b;          
            3'd4: out = a ^ b;       
            3'd5: out = ~a;           
            3'd6: out = a << 1;        
            3'd7: out = (a < b) ? 8'd1 : 8'd0; 
            default: out = 0;
        endcase
    end
endmodule
