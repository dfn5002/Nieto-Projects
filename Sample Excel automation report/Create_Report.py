"""
Sample Excel automation script that will read a list of data from excel and create output file based on rules defined in another sheet.

Rule value breakdown:
Non date columns can be "yes" , "no" or "none". If a date calculation is not needed for that rule then set it to 0.
Date columns will have a value of < or > followed by number of days. For example >365 means more than 1 year ago.


"""
import pandas as pd
import json
from datetime import datetime


def get_day_difference(date_string):
    """
    Calculate the difference in days between a given date and today.

    Args:
        date_string (str): Date in format "2024-12-17 00:00:00"

    Returns:
        int: Number of days difference (positive if date is in past, negative if future)
    """
    given_date = datetime.strptime(date_string, "%Y-%m-%d %H:%M:%S")
    today = datetime.now()
    difference = (today - given_date).days
    return difference



input_file=r'Sample_data.xlsx'
input_sheet='input'

rule_sheet='rules'

dest_file='output.xlsx'
dest_sheet = 'output'

#list of rules from excel sheet
df_rules=pd.read_excel(io=input_file,sheet_name=rule_sheet)
rules=df_rules.to_dict(orient="records")



#read input file
input=pd.read_excel(io=input_file,sheet_name=input_sheet)
data=input.to_dict(orient="records")

output_data=[]



rule_columns = ["Frame", "Lens", "Exam", "Contact Lens Service"]

date_columns= ["Contact Lens Service"]

# determine which column in the rules sheet is the output (first column not in rule_columns)
output_col = "Output"
if output_col is None:
    raise ValueError("No output column found in rules sheet")

# iterate input DataFrame rows.
# i is the index, row is data from the input sheet.

for i,row in enumerate(data):
    match=False
    for rule_num, rule in enumerate(rules):
        match=True
        #go through rule columns
        for c in rule_columns:
            #handle date columns differently
            if c in date_columns:
                #exclude date values that are 0
                if rule[c] ==0 or "none":
                    continue
                print("checking row {0} with rule numb {1}, checking rule spec value of {2}".format(i + 1, rule_num + 1,c))
                #date_op is < or >
                date_op = rule.get(c)[:1]
                diff=get_day_difference(str(row[c]))
                rule_days = int(rule.get(c)[1:])
                if date_op==">":
                    if diff >= rule_days:
                        match=True
                        break
                    else:
                        match=False
                        break
                elif date_op=="<":
                    if diff <= rule_days:
                        match=True
                        break
                    else:
                        match=False
                        break
                continue
            rule_val= rule.get(c).strip().lower()
            row_val=row.get(c).strip().lower()
            print("checking row {0} with rule numb {1}, checking rule spec value of {2}".format(i + 1, rule_num + 1,c))
            if rule_val != row_val:
                match=False
                break

        print("end of checking all rule specs")
        #at this point if all checks are valid then rule is passed.
        if match:
            print("row {0} matched rule numb {1}".format(i + 1, rule_num + 1))
            output_value=rule.get(output_col)
            row[output_col]=output_value
            output_data.append(row)
            break
    if not match:
        print("row {0} did not match rule numb {1}".format(i + 1, rule_num + 1))
        row[output_col]="No Match in rule sheet. Please review criteria."
        output_data.append(row)


df_output=pd.DataFrame(output_data)
df_output.to_excel(dest_file,sheet_name=dest_sheet,index=False)

print("Report complete.")


