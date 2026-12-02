#textoproff - translate simple latex to roff style
#by Piotr Michalak, 2026, BSD 3-Clause license

BEGIN{n=1}
{
    txt[n]=$0
    n++
}

END{
    for(i=1;i<n; i++){
    	gsub(/\. /,"\.\n", txt[i])
       	gsub(/~/,"", txt[i])
    	gsub(/\\textit\{[A-Za-z0-9\,\ \.-]+\}/,"\n\.I &\n", txt[i])
    	gsub(/\\textit\{/,"", txt[i])
    	gsub(/\\citep\{[A-Za-z0-9\,\ -]+\}/,"\n&\n", txt[i])
    	gsub(/\\citep/,"\\ecite", txt[i])
    	split(txt[i], ar, "\n")
    	for (j=0; j< length(ar);j++){
    		if (ar[j]~/^\.[ ]*$/){
    			gsub(/^\.[ ]*/,"\\\\\\&\.", ar[j])
    		}
    		if (ar[j] !~ /^\\ecite/){
    			gsub(/[\{\}]/,"", ar[j])
    		}
    		if (ar[j]=="") {
    			print "\.PP"
    		}else { 
    			print ar[j]
    		}
    	}
  	}
}
