#bibtoref - translate bib to refer style file with key
#by Piotr Michalak, 2026, BSD 3-Clause license

BEGIN{n=-1}

{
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

END{
	for (i=0;i<=n;i++){
		print "%0", bib[i, "type"]
		print "%L", bib[i, "key"]
		for (j=1; j <= nauthor[i]; j++){
			print "%A", bib[i, "author", j]
		} 
		print "%T", bib[i, "title"]
		print "%J", bib[i, "journaltitle"]
		print "%D", bib[i, "year"]
		print "%N", bib[i, "number"]
		print "%V", bib[i, "volume"]
		print "%P", bib[i, "pages"]
		print "%I", bib[i, "publisher"]
		print "%A", bib[i, "address"]
		print " "
	}
}
