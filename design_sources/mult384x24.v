//this module produces a row computation in the Montgomery Multiplication algorithm in module mont_mult384
//it uses parallel DSPs to calculate all partial products followed by a series of cascaded DSPs to perform the final addition  
module mult384x24(input clk,
                  input ce,
                  input sclr,
                  input  [383:0] a,
                  input  [23:0]  b,
                  input  [407:0] c,
                  output [407:0] result); //result + extra carry

    wire [47:0] p [15:0];
    
    wire [383:0] A, B;    
    wire carryout;
    
    genvar i;
    generate
    for(i=0; i<16; i=i+1) begin
        madd24 madd24_inst(clk, ce, sclr,
                           a[24*i + 23: i*24],
                           b,
                           c[24*i + 23: i*24],
                           p[i]);        
    end
    
    for(i=1; i<16; i=i+1) begin
        assign A[24*(i-1) + 23 : 24*(i-1)] = p[i-1][47:24]; 
        assign B[24*(i-1) + 23 : 24*(i-1)] = p[i][23:0];
    end
    
    assign A[383:360] = p[15][47:24];
    assign B[383:360] = c[407:384];
    
    endgenerate    
    
    addsub384 add384_inst(clk,
                          ce,
                          sclr,
                          1'b0,
                          A, B,
                          result[407:24],
                          carryout);
    
    assign result[23:0] = p[0][23:0];
    
endmodule
