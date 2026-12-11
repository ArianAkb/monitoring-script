top -bn1 | grep "Cpu(s)"
free -m | awk 'NR==2 {
  total=$2; used=$3; free=$4;
  used_pct=(used/total)*100;
  free_pct=(free/total)*100;
  printf "Total: %dMB | Used: %dMB (%.2f%%) | Free: %dMB (%.2f%%)\n", total, used, used_pct, free, free_pct
}'
df -m / | awk 'NR==2 {

total=$2; used=$3; avail=$4;

used_pct=(used/total)*100;

free_pct=(avail/total)*100;

printf "Root (/) -> Total: %dMB | Used: %dMB (%.1f%%) | Free/Avail: %dMB (%.1f%%)\n",

total, used, used_pct, avail, free_pct

}'
ps -eo pid,user,%cpu --sort=-%cpu | head -n 6
ps -eo pid,user,%mem,rss --sort=-%mem | head -n 6