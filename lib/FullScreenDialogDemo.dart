// import 'package:flutter/material.dart';
// import 'dart:async';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// // import 'package:intl/intl.dart';
// class FullScreenDialogDemo extends StatefulWidget {
//   @override
//   FullScreenDialogDemoState createState() => new FullScreenDialogDemoState();
// }

// class FullScreenDialogDemoState extends State<FullScreenDialogDemo> {
//   DateTime _fromDateTime = new DateTime.now();
//   DateTime _toDateTime = new DateTime.now();
//   bool _allDayValue = false;
//   bool _saveNeeded = false;

//   Future<bool> _onWillPop() async {
//     if (!_saveNeeded)
//       return true;

//     final ThemeData theme = Theme.of(context);
//     final TextStyle dialogTextStyle = theme.textTheme.subhead.copyWith(color: theme.textTheme.caption.color);

//     return await showDialog<bool>(
//       context: context,
//       child: new AlertDialog(
//         content: new Text(
//           'Discard new event?',
//           style: dialogTextStyle
//         ),
//         actions: <Widget>[
//           new FlatButton(
//             child: const Text('CANCEL'),
//             onPressed: () {
//               Navigator.of(context).pop(false); // Pops the confirmation dialog but not the page.
//             }
//           ),
//           new FlatButton(
//             child: const Text('DISCARD'),
//             onPressed: () {
//               Navigator.of(context).pop(true); // Returning true to _onWillPop will pop again.
//             }
//           )
//         ]
//       )
//     ) ?? false;
//   }

//   @override
//   Widget build(BuildContext context) {
//     final ThemeData theme = Theme.of(context);

//     return new Scaffold(
//       appBar: new AppBar(
//         title: const Text('New event'),
//         actions: <Widget> [
//           new FlatButton(
//             child: new Text('SAVE', style: theme.textTheme.body1.copyWith(color: Colors.white)),
//             onPressed: () {
//               Navigator.pop(context, DismissDialogAction.save);
//             }
//           )
//         ]
//       ),
//       body: new Form(
//         onWillPop: _onWillPop,
//         child: new ListView(
//           padding: const EdgeInsets.all(16.0),
//           children: <Widget>[
//             new Container(
//               padding: const EdgeInsets.symmetric(vertical: 8.0),
//               decoration: new BoxDecoration(
//                 border: new Border(bottom: new BorderSide(color: theme.dividerColor))
//               ),
//               alignment: Alignment.bottomLeft,
//               child: new Text('Event name', style: theme.textTheme.display2)
//             ),
//             new Container(
//               padding: const EdgeInsets.symmetric(vertical: 8.0),
//               decoration: new BoxDecoration(
//                 border: new Border(bottom: new BorderSide(color: theme.dividerColor))
//               ),
//               alignment: Alignment.bottomLeft,
//               child: new Text('Location', style: theme.textTheme.title.copyWith(color: Colors.black54))
//             ),
//             new Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: <Widget>[
//                 new Text('From', style: theme.textTheme.caption),
//                 new DateTimeItem(
//                   dateTime: _fromDateTime,
//                   onChanged: (DateTime value) {
//                     setState(() {
//                       _fromDateTime = value;
//                       _saveNeeded = true;
//                     });
//                   }
//                 )
//               ]
//             ),
//             new Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: <Widget>[
//                 new Text('To', style: theme.textTheme.caption),
//                 new DateTimeItem(
//                   dateTime: _toDateTime,
//                   onChanged: (DateTime value) {
//                     setState(() {
//                       _toDateTime = value;
//                       _saveNeeded = true;
//                     });
//                   }
//                 ),
//                 const Text('All-day'),
//               ]
//             ),
//             new Container(
//               decoration: new BoxDecoration(
//                 border: new Border(bottom: new BorderSide(color: theme.dividerColor))
//               ),
//               child: new Row(
//                 children: <Widget> [
//                   new Checkbox(
//                     value: _allDayValue,
//                     onChanged: (bool value) {
//                       setState(() {
//                         _allDayValue = value;
//                         _saveNeeded = true;
//                       });
//                     }
//                   ),
//                   const Text('All-day'),
//                 ]
//               )
//             )
//           ]
//           .map((Widget child) {
//             return new Container(
//               padding: const EdgeInsets.symmetric(vertical: 8.0),
//               height: 96.0,
//               child: child
//             );
//           })
//           .toList()
//         )
//       ),
//     );
//   }
// }