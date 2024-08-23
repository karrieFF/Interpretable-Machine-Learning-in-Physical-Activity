
install.packages("survey")
install.packages('plyr')
install.packages("missForest")


library ("survey")
library ('plyr')
library('missForest')
library('jtools')

data = read.csv('D:/01-R/02 21_12_17 Age_before imputation -recode.csv')

variables_of_interest <- c('HHID','FIPSST','STRATUM','FWC','PhysAct_21','sports_21','SC_AGE_YEARS','SC_SEX','race7_21','BMI4_21','ToldOverweight_21'
                   ,'Diff2more_21','ScreenTime_21','flrish6to17_21','AdultEduc_21','povlev4_21'
                   ,'WgtConcn_21','FamResilience_21','EventPart_21','SchlSafe_21'
                   ,'bullied_21','SchlEngage_21','SchlMiss_21','NbhdSupp_21','NbhdSafe_21'
                   ,'NbhdAmenities_21','NbhdDetract_21','VideoCOVID_21','MedHistory_21','PlanCare_21')

new_data <- subset(data, select = variables_of_interest)
unique_values = unique(new_data[['FWC']])
unique_values
new_data[new_data == 99] <- NA

# impute missing value
set.seed(42)  # For reproducibility
new_data_after_imputation = missForest(new_data)
new_data_imputation <- new_data_after_imputation$ximp

write.csv(new_data_imputation, file = 'D:\\01-R\\after_imputation_rpackage.csv', row.names = FALSE)

# design survey - weighted
survey_design <- svydesign(
  ids = ~ HHID,  # cluster
  strata = ~ FIPSST+STRATUM, # stratum
  data = new_data_imputation,
  weights = ~FWC   # weighted
)

#For Stata, the following statements are used: 
#• svyset strata FIPSST and STRATUM 
#• svyset psu HHIDS (for the Screener) or HHID (for the Topical) 
#• svyset pweight FWH (household weight, Screener) or C_FWS (child weight, Screener) or FWC (selected child weight, Topical)” (Margaret Behlen, p. 16) (pdf)


# design survey - unweighted
survey_design2 <- svydesign(
  ids = ~ HHID,  # cluster
  strata = ~ FIPSST+STRATUM, # stratum
  data = data   # weighted
)

# process to calculate weighted frequency
table_result <- svytable(~SC_AGE_YEARS, survey_design)
percent_table <- prop.table(table_result) * 100
percent_table

#process to calculate unweighted frequency
table_result2 <- svytable(~SC_AGE_YEARS, survey_design2)
percent_table2 <- prop.table(table_result2) * 100
percent_table2

# Calculate mean
# Calculate weighted mean for each variable
options(survey.lonely.psu = "adjust")
mean_results <- lapply(variables_of_interest, function(variable) {
  svymean(as.formula(paste0("~", variable)), design = survey_design)
})
mean_results

# Calculate weighted SD for each variable
SD_results <- lapply(variables_of_interest, function(variable) {
  sqrt(svyvar(as.formula(paste0("~", variable)), design = survey_design)
       )
})
SD_results

svymean(~PhysAct_21, design = survey_design)

c('HHID','FIPSST','STRATUM','FWC','PhysAct_21','sports_21','SC_AGE_YEARS','SC_SEX','race7_21','BMI4_21','ToldOverweight_21'
  ,'Diff2more_21','ScreenTime_21','flrish6to17_21','AdultEduc_21','povlev4_21'
  ,'WgtConcn_21','FamResilience_21','EventPart_21','SchlSafe_21'
  ,'bullied_21','SchlEngage_21','SchlMiss_21','NbhdSupp_21','NbhdSafe_21'
  ,'NbhdAmenities_21','NbhdDetract_21','VideoCOVID_21','MedHistory_21','PlanCare_21')

# calculate correlation 
corr_results <- svycor(~PhysAct_21+sports_21+SC_AGE_YEARS+SC_SEX+race7_21+BMI4_21+ToldOverweight_21
                       +Diff2more_21+ScreenTime_21+flrish6to17_21+AdultEduc_21+povlev4_21
                       +WgtConcn_21+FamResilience_21+EventPart_21+SchlSafe_21
                       +bullied_21+SchlEngage_21+SchlMiss_21+NbhdSupp_21+NbhdSafe_21
                       +NbhdAmenities_21+NbhdDetract_21+VideoCOVID_21+MedHistory_21+PlanCare_21, design = survey_design, sig.stats = TRUE)
corr_results
#But if you save the svyvar object, you can see that there’s more than meets the eye.
cors_matrix <- corr_results$cors
cors_matrix
p_values_matrix <- corr_results$p.values
p_values_matrix
