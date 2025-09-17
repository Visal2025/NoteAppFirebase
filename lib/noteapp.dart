import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:noteapp_firebase/database.dart';
import 'package:random_string/random_string.dart';

class noteappFirebase extends StatefulWidget {
  const noteappFirebase({super.key});

  @override
  State<noteappFirebase> createState() => _noteappFirebaseState();
}

class _noteappFirebaseState extends State<noteappFirebase> {
  TextEditingController titleController=TextEditingController();
  TextEditingController categoryController=TextEditingController();
  TextEditingController descriptionController=TextEditingController();
  TextEditingController dateController=TextEditingController();


  Stream<QuerySnapshot>? NoteStream;

  bool isEditMode=false;
  String? editingNoteId;

getontheload()async{
  NoteStream=await DataBase.getNoteappDetails();
  setState(() {
    
  });
}
void _resetEditMode(){
  setState(() {
    isEditMode=false;
    editingNoteId=null;
  });
}
 void initState(){
  super.initState();
  getontheload();
 }
  Widget allNoteDetails(){
    return StreamBuilder(stream: NoteStream, builder: (context,AsyncSnapshot<QuerySnapshot> snapshot){
     if(snapshot.connectionState==ConnectionState.waiting){
      return Center(child: CircularProgressIndicator());
     }
     if(snapshot.hasError){
      return Text("An Error has occured ${snapshot.error}");
     }
     if(!snapshot.hasData || snapshot.data!.docs.isEmpty){
      return Center(child: Text("Data is not available"));
     }
     return Padding(padding: const EdgeInsets.all(8),
     child: GridView.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2,mainAxisSpacing: 8,
      crossAxisSpacing: 8),
      itemCount: snapshot.data!.docs.length, 
      itemBuilder: (context,index){
        DocumentSnapshot Ds=snapshot.data!.docs[index];
        return Container(
          height:150,
          width: 300,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: Colors.black,
            
          ),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("" + (Ds["title"]??"N/A"),
                style: TextStyle(color: Colors.white,fontSize: 20),),
                Text("" + (Ds["category"]??"N/A"),
                style: TextStyle(color: Colors.white,fontSize: 18),),
                Text("" + (Ds["description"]??"N/A"),
                style: TextStyle(color: Colors.white,fontSize: 15),),
                Row(
                  children: [
                    Text("" + (Ds["date"]??"N/A"),
                    style: TextStyle(color: Colors.white,fontSize: 12),),
                    Spacer(),
                    IconButton(onPressed: (){
                      setState(() {
                        isEditMode=true;
                        editingNoteId=Ds.id;
                        titleController.text=Ds["title"];
                        descriptionController.text=Ds["description"];
                        categoryController.text=Ds["category"];
                        dateController.text=Ds["date"];
                      });
                      _showBottomsheet(context);
                      
                    }, icon: Icon(Icons.edit,color: Colors.blue,)),
                    IconButton(onPressed: (){
                      showDialog(context: context, builder: (BuildContext dialogueContext){
                        return AlertDialog(
                          title: Text("Do you want to delete this note?"),
                          actions: [TextButton(onPressed: ()async{
                            try{
                            Navigator.pop(dialogueContext);
                            await DataBase.deleteNoteappDetails(Ds.id);
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text("Note Deleted Successfully")));
                            }catch(e){
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Delete error:$e"),));
                            }
                          }, child: Text("Delete")),
                          TextButton(onPressed: (){
                            Navigator.pop(context);
                          }, child: Text("cancel"))],
                        );
                      });
                    }, 
                    icon: Icon(Icons.delete,color: Colors.red,)),
                  ],
                )
              ],
            ),
          ),
        );
      }),);
    });
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Noteapp Firebase"),backgroundColor: Colors.blue,),
      body: Container(
        child: Column(
          children: [Expanded(child: allNoteDetails())],
        ),
      ),
      floatingActionButton: FloatingActionButton(onPressed: (){_resetEditMode();
        _showBottomsheet(context);},child: Text("+",style: TextStyle(fontSize: 15),),),
    );
  }

  void _showBottomsheet(BuildContext context) {
    showModalBottomSheet(
      context: context, builder: (BuildContext context){
        return Container(
          height: 400,
          width: 400,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Text(isEditMode?"Edit Note":"Add New Note",style: TextStyle(fontSize: 20,fontWeight: FontWeight.bold),),
                SizedBox(height: 15),
                TextField(controller: titleController,
                  decoration: InputDecoration(labelText: "Title"),),
                TextField(controller: categoryController,
                  decoration: InputDecoration(labelText: "Category"),),
                TextField(controller: descriptionController,
                  decoration: InputDecoration(labelText: "Description"),),
                TextField(controller: dateController,
                  decoration: InputDecoration(labelText: "Date"),),
                SizedBox(height: 10),
                Row(
                  children: [
                    ElevatedButton(onPressed: ()async{

                      try{
                        if(isEditMode && editingNoteId!=null){
                          Map<String,dynamic>updateInfo={
                            "title":titleController.text,
                            "category":categoryController.text,
                            "description":descriptionController.text,
                            "date":dateController.text
                          };
                          await DataBase.updateNoteappDetails(editingNoteId!, updateInfo);
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Note updated successfully")));
                        }
                        else{
                          String id= randomAlphaNumeric(10);
                      Map<String,dynamic> noteappInfoMap={
                        "title":titleController.text,
                        "category":categoryController.text,
                        "description":descriptionController.text,
                        "date":dateController.text,
                      };
                      setState(() {
                        titleController.clear();
                        categoryController.clear();
                        descriptionController.clear();
                        dateController.clear();
                        Navigator.pop(context);
                      });
                      await DataBase.addNoteappDetails(
                        noteappInfoMap,id
                      );
                      showDialog(context: context, builder: (BuildContext context){
                        return AlertDialog(
                          title: Text("Note added successfully"),
                          actions: [TextButton(onPressed: (){}, child: Text("ok"))],
                        );
                      });
                        }
                        _resetEditMode();
                      }catch(e){
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error:$e")));
                      }
                      
                    },
                     child: Text(isEditMode?"update":"Add")),
                    SizedBox(width: 5),
                    ElevatedButton(onPressed: (){_resetEditMode();
                    titleController.clear();
                    categoryController.clear();
                    descriptionController.clear();
                    dateController.clear();
                      Navigator.pop(context);

                    }, child: Text("Cancel")),
                  ],
                )
              ],
            ),
          ),
        );
      });
  }
}