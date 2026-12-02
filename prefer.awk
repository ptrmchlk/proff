#prefer - bib to bibliography for roff files
##by Piotr Michalak, 2026, BSD 3-Clause license

BEGIN{
	n  = -1
	ll = 1
}

FILENAME == ARGV[1]{ 
	if ($0 ~ /^@/) {
		sub(/\{/," = ", $0)
	}
	FS="="
	sub(/\ $/,"",$1)
	sub(/^\ /,"",$2)
	sub(/\}$/,"",$1)
	sub(/^\t+/,"",$1)
	sub(/^\ +/,"",$1)
	
	gsub(/\\textit\{[A-Za-z ]+\}/,"\\fI&\\fR",$2)
	gsub(/\\emph\{[A-Za-z ]+\}/,"\\fI&\\fR",$2)
	gsub(/\\&/,"\\\&",$2)
	gsub(/--/,"\\(en",$2)
	gsub(/---/,"\\(em",$2)
	
	gsub(/\\textit\{/,"",$2)
	gsub(/,$/,"",$2)
	gsub(/[\}\{]+/,"",$2)
	
	OFS = "\t"
	toprint="@article, @book, title, author, journaltitle, year, volume, number, pages, publisher, address"
	if (match(toprint, $1)>0){
		if ($1 ~/@/) {
			n++
			sub(/@/, "", $1)
			bib[n, "type"] = $1 
			bib[n, "key"] = $2
		}else if($1=="author"){
			gsub(/\./,"", $2)
			nauthor[n]=split($2, authors, " and ")
			for (i=1; i <= nauthor[n]; i++){
				bib[n, "author", i] = authors[i]
			} 
		}else{
			bib[n, $1] = $2
		}	
	}
}

FILENAME == ARGV[2]{
    txt[ll]=$0
    ll++
}

END{	
	for (i=0;i<=n;i++){
		for (j=1; j <= nauthor[i]; j++){
			sub(/,\ [A-Za-z]+\-[A-Z]/,"&%",bib[i, "author", j]) 
			sub(/%[A-Za-z\- \ ]*/,".",bib[i, "author", j])
			gsub(/\ [A-Z]/,"&%",bib[i, "author", j])
			gsub(/%[a-z]*/,".",bib[i, "author", j])
		}		
		if (nauthor[i] == 1) {
			aut = bib[i, "author", 1]
			gsub(/\,[ A-Za-z\-\.]*/,"",aut)	
		}else if (nauthor[i] == 2){
			aut1 = bib[i, "author", 1]
			gsub(/\,[ A-Za-z\-\.]*/,"",aut1)
			aut2 = bib[i, "author", 2]
			gsub(/\,[ A-Za-z\-\.]*/,"",aut2)
			aut = sprintf("%s and %s", aut1, aut2)
		}else{
			aut = bib[i, "author", 1]
			gsub(/\,[ A-Za-z\-\.]*/,"",aut)
			aut = sprintf("%s \\fIet. al.\\fR", aut)	
		}	
		intext[bib[i, "key"]] = sprintf("%s, %s", aut, bib[i, "year"])
	}

	for (i=1; i<=ll;i++) {
		if (txt[i] ~/^.CIT/){
			FS=" "
			$0=txt[i]
			cited[$2] = i 
			cit = sprintf("\(%s\)", intext[$2])
			
			if ($3 ~ /f/) gsub(/[\(\)]*/,"",cit)
			if ($3 ~ /\./) cit = sprintf("%s\.", cit)
			if ($3 ~ /\,/) cit = sprintf("%s\,", cit)
			if ($3 ~ /s/) cit = sprintf("%s\ ", cit)
			if ($3 ~ /e/) cit = sprintf("%s\n", cit)
			printf("%s", cit)			
		}else{
			print txt[i]
		}
	}


	for (i=0;i<=n;i++){
			
			if (bib[i, "key"] in cited){
				printf(".XP\n")	
				if (nauthor[i] == 1){
					printf("%s",  bib[i, "author", 1])
				}
				else if (nauthor[i] == 2){
					printf("%s and %s",  bib[i, "author", 1], bib[i, "author", 2])
				}else{
					for (j=1;j<(nauthor[i]-1);j++){ 
						printf("%s, ",  bib[i, "author", j])
					}
					printf("%s and %s",
					bib[i, "author", (nauthor[i]-1)], bib[i, "author", nauthor[i]])
				}

				if (bib[i, "type"]~/article/) {
					printf(" (%s). %s. \\fI%s\\fR, %s(%s):%s\n",
					bib[i, "year"], bib[i, "title"], bib[i, "journal"],
					bib[i, "volume"],bib[i, "number"],bib[i, "pages"])
				}else if (bib[i,"type"]~/book/){
					printf(" (%s). %s. %s, %s\n",
					bib[i, "year"], bib[i, "title"],
					bib[i, "publisher"], bib[i, "address"])
				}
		    }
	}
}
