
module digital_lock(input in,
                    input clk,
                    input reset,
                    input enter,
                    output wrong,
                    output unlocked);
  
  parameter PASSWORD=4'b1011;
  
  parameter IDLE=4'b0000, COLLECT=4'b0001, S1=4'b0010 ,S2=4'b0011, S3=4'b0100, S4=4'b0101, UNLOCKED=4'b0110, SUBMIT=4'b1000, WRONG=4'b0111;
  reg [3:0] state, next_state;
  reg [3:0] code;
  
  always@(*) begin
    case(state)
      IDLE: next_state=enter?COLLECT:IDLE;
      COLLECT: begin
        next_state=S1;
      end
      S1: begin
        next_state= enter?S2:S1;
       
      end
      S2: begin
        next_state=enter?S3:S2;
        
      end
      S3:begin
        next_state=enter?S4:S3;
        
      end
      S4: begin
        next_state=enter?SUBMIT:S4;
        
      end
      SUBMIT: begin
        next_state=(code==PASSWORD) ? UNLOCKED: WRONG;
      end
      WRONG: next_state=IDLE;
      UNLOCKED: next_state=IDLE;
    endcase
  end
  
  always@(posedge clk) begin
    if(reset)
      state<=IDLE;
    else
      state<=next_state;
  end
  
  always@(posedge clk) begin
    if(reset)
      code<=4'b0000;
    else
      case(state)
      S1: code[3]<=in;
      S2: code[2]<=in;
      S3: code[1]<=in;
      S4: code[0]<=in;
      
    
    endcase
  end
  
  
  assign unlocked=(state==UNLOCKED);
  assign wrong=(state==WRONG);
  
endmodule
     



     module tb_digitallock();
  reg in;
  reg reset;
  reg clk;
  reg enter;
  wire wrong;
  wire unlocked;
  
  digital_lock uut(.clk(clk),.reset(reset),.in(in),.enter(enter),.wrong(wrong),.unlocked(unlocked));
  
  initial begin
    clk=0;
  end
  always begin
    #5 clk=~clk;
  end
  
  task enter_bit(input inbit);
  begin
    in= inbit;
    enter=1;
    #10;
    enter=0;
    #10;
    end
  endtask
  
  
  initial
    begin
      $monitor($time,"in=%b,enter=%b,wrong=%b,unlocked=%b,reset=%b",in,enter,wrong,unlocked,reset);
      enter=0; in=0; reset=1;
      #10 reset=0;
      
      enter_bit(1);
      enter_bit(0);
      enter_bit(1);
      enter_bit(1);
      
      enter=1;
      #10;
      enter=0;
      
      #20;
      
      reset=1;
      #10;
      reset=0;
      
      enter_bit(1);
      enter_bit(1);
      enter_bit(1);
      enter_bit(0);
      
      enter=1;
      #10;
      enter=0;
      #20;
      
      $finish;
    end
endmodule
      
  

       
      
  

      
      
  
  