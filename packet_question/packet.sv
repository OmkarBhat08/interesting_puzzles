class packet;
  rand bit [15:0] dest_addr;
  rand int payload;
  rand bit error_flag;
  constraint constr_dest_addr{dest_addr inside {[0:15]};}
endclass

class packet_q;
  packet pq[$];
  rand int pq_size;
  constraint constr_pq_size{pq_size inside{[20:30]};}

  function void post_randomize();
    for(int i=0; i<pq_size; i++)
    begin
      packet p = new();
      p.randomize();
      pq.push_back(p);
    end
  endfunction

  function void display_packets();
    foreach(pq[i])
    begin
      $display("Packet %0d", i+1);
      $display("dest_addr = ", pq[i].dest_addr);
      $display("payload = ", pq[i].payload);
      $display("error_flag = ", pq[i].error_flag);
      $display("-----------------------------------------");
    end
  endfunction

  function void remove_duplicate_dest_addr();
    for(int i=0; i<pq.size(); i++)
      for(int j=i; j<pq.size(); j++)
      begin
        if(i!=j)
          if(pq[i].dest_addr == pq[j].dest_addr)
          begin
            $display("pq[%0d].dest_addr =%0d and pq[%0d].dest_addr =%0d removing index %0d", i, pq[i].dest_addr, j, pq[j].dest_addr, j);
            pq.delete(j);
          end
      end
  endfunction

  function int count_error_flag();
    int count;
    foreach(pq[i])
      if(pq[i].error_flag == 1)
        count++;
    return(count);
  endfunction

  function int most_frequent_dest_addr();
    int frequency_arr[int];
    int most_frequent;
    int highest_frequency = 0;
    foreach(pq[i])
    begin
      if(frequency_arr.exists(pq[i].dest_addr))
        frequency_arr[pq[i].dest_addr] ++;
      else
        frequency_arr[pq[i].dest_addr] = 1;
    end

    foreach(frequency_arr[i])
      if(frequency_arr[i] > highest_frequency)
        most_frequent = i;
    return(most_frequent);

  endfunction

endclass

module test();
  packet_q packet_q_h;
  int most_frequent_dest_addr;
  initial
  begin
    packet_q_h = new();
    packet_q_h.randomize();
    packet_q_h.display_packets();

    packet_q_h.remove_duplicate_dest_addr();
    $display("After removing duplicate dest_addr packets:");
    packet_q_h.display_packets();

    $display("Number of packets having error_flag as 1 are: %0d", packet_q_h.count_error_flag());

    most_frequent_dest_addr = packet_q_h.most_frequent_dest_addr();
    $display("Most frequent dest_addr is : %0d", most_frequent_dest_addr);
    #10 $finish;
  end
endmodule
