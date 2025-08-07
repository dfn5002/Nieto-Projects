""""
author: dfn5002
Objective- Merge CSV / Excel files into one single file. 

"""""
from tkinter import *
from tkinter import filedialog, messagebox
import traceback

import pandas as pd
import json
import os

root = Tk()
root.title('ReportMerge')

l1=Label(root,text="Enter name for Final File (don't add extension)")
l1.grid(row=0,column=0)

l2=Label(root,text="Path to Folder(Do not Touch)")
l2.grid(row=1,column=0)

l3=Label(root,text="Select source type")
l3.grid(row=3,column=0)

l3=Label(root,text="Select dest type")
l3.grid(row=4,column=0)

root.geometry('1000x500')

#define Entries
file_text=StringVar()
e1=Entry(root,textvariable=file_text,width=70)
e1.grid(row=0,column=1)

folder_text=StringVar()
e2=Entry(root,textvariable=folder_text,width=70)

e2.grid(row=1,column=1)

source_type=StringVar()
dest_type=StringVar()


choices=['excel','csv']

for index,text in enumerate(choices):
    source_choice=Radiobutton(root,text=text,variable=source_type,value=text)
    dest_choice = Radiobutton(root, text=text, variable=dest_type, value=text)
    source_choice.grid(row=3,column=index+1)
    dest_choice.grid(row=4, column=index + 1)


#put in folder path and returns array with full list of each FILE in folder
def list_full_paths(directory):
    block=[]
    ext_block=[]
    for item in os.scandir(directory):
        ext=os.path.splitext(item)[1]
        if item.is_file() and (ext == '.csv' or ext == '.xlsx'or ext == '.xls'):
            #print("This is item.name {0}".format(item.name))
            #normalize file path returned from OS
            path_detail=os.path.normpath(item)
            #print(path_detail, item.name)
            block.append(path_detail)
    print(block)
    return block

def file_check(file_name):
    #check to see if file already exists.
    if os.path.exists(file_name):
        return True
    else:
        return False

def source_type_check(user_selection,directory):
    #check to see if source files are of the same type as selected source type.
    files=list_full_paths(directory)
    if not files:
        return False
    for file in files:
        if user_selection == "csv" and not file.endswith('.csv'):
            return False
        elif user_selection == "excel" and not (file.endswith('.xlsx') or file.endswith('.xls')):
            return False
    return True

def merge():
    #checking for file type selection
    if not source_type.get() or not dest_type.get():
        output.insert(END,"Please select source and destination file types")
        return
    folder_text1 = os.path.normpath(filedialog.askdirectory())
    e2.delete(0, END)  # Clear the entry box before inserting new text
    e2.insert(END, folder_text1)
    dir = r"{0}".format(folder_text1)
    #validate user entered file name
    if file_text.get()== "":
        output.insert(END,"Please enter a file name")
        return
    file=file_text.get()

    file_types={'csv':'.csv','excel':'.xlsx'}
    if source_type.get() == "csv":
        print("Source is CSV")
    elif source_type.get() == "excel":
        print("Source is Excel")

    if dest_type.get() == "csv":
        print("Destination is CSV")
    elif dest_type.get() == "excel":
        print("Destination is Excel")
    file=file + file_types[dest_type.get()]
    #check to see if source files are of the same type as selected source type.
    if not source_type_check(source_type.get(),dir):
        messagebox.showwarning("Source File Type Mismatch","Source files do not match selected source type. Please check and try again.")
        return

    final_file = os.path.join(folder_text1,file)
    final_file= os.path.normpath(final_file)

    if file_check(final_file):
        output.insert(END,"File name already exists. Please change file name and try again.")
        return

    output.delete(0.0, END)
    output.insert(END, "Destination of combofile: {0}".format(final_file))
    output.insert(END, "\n")
    output.insert(END,"Folder path to check: \n {0}".format(dir))
    output.insert(END, "\n")
    output.insert(END, "Contains following Files: \n")
    files=list_full_paths(dir)
    #output the list of files to be combined
    for item in files:
        print (item)
        output.insert(END, "{0}".format(item))
        output.insert(END, "\n")

    try:
        if source_type.get() == "csv" and dest_type.get() == "csv":
            df = pd.concat(map(pd.read_csv, list_full_paths(dir)), ignore_index=True)
            df.to_csv(final_file, index=False)

        elif source_type.get() == "csv" and dest_type.get()== "excel":
            df= pd.concat(map(pd.read_csv, list_full_paths(dir)), ignore_index=True)
            df.to_excel(final_file, index=False)
        elif source_type.get() == "excel" and dest_type.get() == "csv":
            df=pd.concat(map(pd.read_excel, list_full_paths(dir)), ignore_index=True)
            df.to_csv(final_file, index=False)
        elif source_type.get() == "excel" and dest_type.get() == "excel":
            df=pd.concat(map(pd.read_excel, list_full_paths(dir)), ignore_index=True)
            df.to_excel(final_file, index=False)
    except Exception as e:
        output.insert(END, "Error: {0}".format(e))
        output.insert(END, "\n")
        output.insert(END, "Traceback: {0}".format(traceback.format_exc()))
        return

    if os.path.exists(final_file):
        output.insert(END, "File created Successfully")
    else:
        output.insert(END, "File not Found after combining source files")

combine=Button(root,text="MERGE",width=12,command=merge)
combine.grid(row=0,column=2)


#output box
output=Text(root,height=20,width=80,wrap=WORD)
output.grid(row=6,column=1,rowspan=6,columnspan=2)
output.insert(END, "Welcome to ReportMerge!\n")
output.insert(END, "This will combine all source files in the selected folder into a single file.\n")
output.insert(END, "1. Enter a name for the final file (without extension).\n")
output.insert(END, "2. Select Source and Destination File types.\n")
output.insert(END, "3. Press Merge to select folder and merged file will be created.\n")
root.mainloop()
