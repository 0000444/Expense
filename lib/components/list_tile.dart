import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';


/*

Reusability

Separation of UI & Logic

Clean Code

Scalability
*/


// class MyListTile extends StatelessWidget {
//   final int index;
//   final String name;
//   final String amount;
//   final String datetime;
//   final IconData? icon; // <-- add this
//   final void Function(BuildContext)? onEditPressed;
//   final void Function(BuildContext)? onDeletePressed;
//
//   const MyListTile({
//     super.key,
//     required this.index,
//     required this.name,
//     required this.amount,
//     required this.datetime,
//     this.icon,
//     required this.onEditPressed,
//     required this.onDeletePressed,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6),
//       child: SlidableAutoCloseBehavior(
//         child: Slidable(
//           key: ValueKey(index),
//           endActionPane: ActionPane(
//             motion: const StretchMotion(),
//             children: [
//               // Edit Action
//               SlidableAction(
//                 onPressed: onEditPressed,
//                 icon: Icons.edit,
//                 backgroundColor: Colors.blueGrey,
//                 foregroundColor: Colors.white,
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               const SizedBox(width: 4),
//               // Delete Action
//               SlidableAction(
//                 onPressed: onDeletePressed,
//                 icon: Icons.delete,
//                 backgroundColor: Colors.redAccent,
//                 foregroundColor: Colors.white,
//                 borderRadius: BorderRadius.circular(12),
//               ),
//             ],
//           ),
//           child: Container(
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(16),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.grey.withOpacity(0.15),
//                   blurRadius: 6,
//                   offset: const Offset(0, 4),
//                 ),
//               ],
//             ),
//             child: ListTile(
//               contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//               leading: CircleAvatar(
//                 radius: 18,
//                 backgroundColor: Colors.grey[300],
//                 child: Text(
//                   "${index + 0 }",
//                   style: const TextStyle(fontWeight: FontWeight.bold),
//                 ),
//               ),
//               title: Row(
//                 children: [
//                   if (icon != null) ...[
//                     Icon(icon, size: 18, color: Colors.blue),
//                     const SizedBox(width: 6),
//                   ],
//                   Expanded(
//                     child: Text(
//                       name,
//                       style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
//                       overflow: TextOverflow.ellipsis, // prevents overflow
//                     ),
//                   ),
//                 ],
//               ),
//
//               subtitle: Text(
//                 "₹$amount",
//                 style: const TextStyle(
//                   color: Colors.green,
//                   fontWeight: FontWeight.w500,
//                 ),
//               ),
//               trailing: Text(
//                 datetime,
//                 style: TextStyle(
//                   fontSize: 12,
//                   color: Colors.grey[600],
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

class MyListTile extends StatelessWidget {
  final int index;
  final String name;
  final String amount;
  final String datetime;
  final IconData? icon; // optional icon
  final void Function(BuildContext)? onEditPressed;
  final void Function(BuildContext)? onDeletePressed;

  const MyListTile({
    super.key,
    required this.index,
    required this.name,
    required this.amount,
    required this.datetime,
    this.icon,
    required this.onEditPressed,
    required this.onDeletePressed,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6),
      child: SlidableAutoCloseBehavior(
        child: Slidable(
          key: ValueKey(index),
          endActionPane: ActionPane(
            motion: const StretchMotion(),
            children: [
              SlidableAction(
                onPressed: onEditPressed,
                icon: Icons.edit,
                backgroundColor: Colors.blueGrey,
                foregroundColor: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              const SizedBox(width: 4),
              SlidableAction(
                onPressed: onDeletePressed,
                icon: Icons.delete,
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
            ],
          ),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.15),
                  blurRadius: 6,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: icon != null
                  ? CircleAvatar(
                radius: 25,
                backgroundColor: Colors.grey[300],
                child: Icon(icon, color: Colors.blue, size: 20),
              )
                  : CircleAvatar(
                radius: 18,
                backgroundColor: Colors.grey[300],
                child: Text(
                  "$index",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              title: Text(
                name,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                "₹$amount",
                style: const TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.w500,
                ),
              ),
              trailing: Text(
                datetime,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
