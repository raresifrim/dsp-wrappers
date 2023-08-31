//this module produces a row computation in the Montgomery Multiplication algorithm in module mont_mult384
//it uses parallel DSPs to calculate all partial products followed by a series of cascaded DSPs to perform the final addition  
module mult384x64(input clk,
                  input ce,
                  input sclr,
                  input  [383:0] a,
                  input  [63:0]  b,
                  input  [447:0] c,
                  output [447:0] result); //result + extra carry

    wire [127:0] p [5:0];
    wire [383:0] A, B;    
    wire carryout;
    
    genvar i;
    generate
    for(i=0; i<6; i=i+1) begin
        madd64 madd64_inst(clk, ce, sclr,
                           a[64*i + 63: i*64],
                           b,
                           c[64*i + 63: i*64],
                           p[i]);        
    end
    
    for(i=1; i<6; i=i+1) begin
        assign A[64*(i-1) + 63 : 64*(i-1)] = p[i-1][127:64]; 
        assign B[64*(i-1) + 63 : 64*(i-1)] = p[i][63:0];
    end
    
    assign A[383:320] = p[5][127:64];
    assign B[383:320] = c[447:384];
    
    endgenerate    
    
    addsub384 add384_inst(clk,
                          ce,
                          sclr,
                          1'b0,
                          A, B,
                          result[447:64],
                          carryout);
    
    assign result[63:0] = p[0][63:0];
    
endmodule
