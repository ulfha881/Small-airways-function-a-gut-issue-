#analysis="main"
analysis="main"
sort_type="cluster"

library(ggplot2)
library(hrbrthemes)
library(haven)
setwd("/proj/sens2024569/lung_function_data/Results/")
data=read_dta("heatmap_data_Martin.dta")
#data$est_5_95=log(data$est_5_95)
# Dummy data
nrow(data)
nrow(data)
table(data$Variable)

tmp=data$maintax
tmp=unique(tmp)
tmp=as.character(tmp) #NEW
parse(text = "italic(Alectryocaccomicrobium~faecavium)")
data$sort_order=factor(data$sort_order,labels=tmp)
#levels(data$sort_order)<-tmp

print("SORT ORDER")
print(head(data$sort_order))
print("TMP")
print(head(tmp))


#data$sort_order2=factor(data$sort_order2,labels=c("x5","fres","ax","r5","r20","hscrp"))
#data$sort_order=factor(data$sort_order)
#data$type=factor(data$type,labels=c("x5","fres","ax","r5","r20","hscrp"))

heater<-function(a){
gr=paste0("^",a)
b=a
if (a=="r5") b=expression(italic(R)[5])
if (a=="r20") b=expression(italic(R)[20])
if (a=="x5") b=expression(atop(italic(X)[5], phantom("")^scriptstyle("(reverse)")))
if (a=="fres") b=expression(italic(f)[res])
if (a=="ax") b=expression('A'*italic(X))

tmp=NULL
data2=data[grepl(gr,data$Variable),]
library(dplyr)
#data2$sig=""
#data2$sig[data2$pvalue<0.05]="*"
#data2$sig[data2$qvalue<0.05]="**"

#scale_y_discrete(labels = function(x) parse(text = x))+
#scale_x_discrete(labels = function(x) parse(text = x))

if (a!="x5"){
	g1=ggplot(data2, aes(type, sort_order)) + 
	  geom_tile(aes(fill= est_5_95),alpha=0.7,colour="white") +
	  scale_fill_gradient2(low="darkblue", mid="white",high="darkred",midpoint=0)+labs(sort_order=NULL)+
	  labs(x=b)+
	  theme(
		axis.title.y = element_blank(),   # Remove maintax-axis
	        axis.text.y = element_blank(),
	        axis.ticks.y = element_blank(),
		axis.title.x = element_text(margin = margin(t = 5)),
	        panel.grid.major.y = element_blank(),
	        axis.text.x = element_text(size=7,angle=45,hjust=1),
		plot.margin = margin(t = 10, r = 10, b = 25, l = 10),
		legend.position="none"
	        )
	  g1=g1+geom_text(data=data2,aes(type,sort_order,label=sig),color="black",size=3,vjust=0.75)
}
if (a=="x5"){
	g1=ggplot(data2, aes(type, sort_order)) + 
	  geom_tile(aes(fill= est_5_95),alpha=0.7,colour="white") +
	  scale_fill_gradient2(low="darkblue", mid="white",high="darkred",midpoint=0)+labs(sort_order=NULL)+
	  labs(x=b)+
	  theme(
		axis.title.y = element_blank(),   # Remove maintax-axis
	        axis.text.y = element_blank(),
	        axis.ticks.y = element_blank(),
		axis.title.x = element_text(margin = margin(t = 5),vjust = -2.5),
	        panel.grid.major.y = element_blank(),
	        axis.text.x = element_text(size=7,angle=45,hjust=1),
		plot.margin = margin(t = 10, r = 10, b = 25, l = 10)
	        )+
		guides(fill = guide_colorbar(
		title = "",
  		barwidth = 1, 
  		barheight = 15,
  		label.position = "right"))
	  g1=g1+geom_text(data=data2,aes(type,sort_order,label=sig),color="black",size=3,vjust=0.75)
}
  data2<<-data2
      return(g1)
}
#axis.title.x = element_text(vjust=1,hjust=0.5),
g6=heater("x5")
g2=heater("r5")
g1=heater("r20")
#g3=heater("neut")
g5=heater("fres")
if (analysis!="sensitivity") g0=heater("CRP")
g4=heater("ax")
#
library(patchwork)
#här kan man diskutera ... mean? det är ju lite olika N här.
data=data%>%group_by(sort_order)%>%summarize(prev=mean(prevalence))
g7=ggplot(data,aes(y=sort_order,x=prev))+geom_col(width=0.5)+labs(x=NULL,y=NULL)+
  theme(axis.text.y=element_text(size=6),
	axis.text.x=element_blank(),
	plot.margin = margin(t = 10, r = 10, b = 25, l = 10),
	axis.ticks.x = element_blank())+
	scale_y_discrete(labels = function(x) parse(text = x))+
  	scale_x_continuous(breaks=c(0,0.5,1),limits=c(0,1.1))

#forcats::fct_rev(sort_order)

#scale_y_reverse()
#+scale_y_reverse()

#axis.title.x = element_blank(),   # Remove y-axis
#axis.text.x = element_blank(),
#axis.ticks.x = element_blank(),
#panel.grid.major.x = element_blank(),
#g2|g1
#plot_layout(widths = c(1, 1.5))
if (analysis=="sensitivity"){
	combined=g7|g6|g5|g4|g2|g1
	test=combined+plot_layout(widths = c(0.35,1.5,1.5,1.5,1.5,1.5),guides = "collect") & theme(plot.margin = margin(b=10, t=0, r=0, l=0))
}
if (analysis!="sensitivity"){
	combined=g7|g6|g5|g4|g2|g1|g0
	test=combined+plot_layout(widths = c(0.35,1.5,1.5,1.5,1.5,1.5,1.5),guides = "collect") & theme(plot.margin = margin(b=10, t=0, r=0, l=0))
}
ggsave(paste0("/proj/nobackup/sens2024569/wharf/ulfha881/ulfha881-sens2024569/heatmap_",analysis,"_",sort_type,".tiff"))
ggsave(paste0("/proj/nobackup/sens2024569/wharf/ulfha881/ulfha881-sens2024569/heatmap_",analysis,"_",sort_type,".eps"))

#g3
#g2
#g1
#g0
#combined+
  #theme(plot_margin=margin(0,0,0,0))
 # plot_layout(guides = "collect") & theme(plot.margin = margin(0, 0, 0, 0))

#,guides="collect"
#+theme_ipsum()
setwd("/proj/nobackup/sens2024569/wharf/ulfha881/ulfha881-sens2024569/")
