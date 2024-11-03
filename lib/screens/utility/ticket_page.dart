import 'package:flutter/material.dart';

class TicketPage extends StatefulWidget {
  const TicketPage({Key? key}) : super(key: key);

  @override
  _TicketPageState createState() => _TicketPageState();
}

class _TicketPageState extends State<TicketPage> {
  final List<Movie> movies = [
    Movie('Wizkid', 'Starboy in Place', 'assets/images/wizzy.jpeg'),
    Movie('Asake', 'Mr. Money with the bag', 'assets/images/asake.jpg'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(80.0),
        child: AppBar(
          flexibleSpace: ClipRRect(
            //borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
            child: Container(
              decoration: BoxDecoration(
                color: Color(0xFF722F37),
                image: DecorationImage(
                  image: AssetImage(
                      'assets/background.png'), // Add your background image here
                  fit: BoxFit.cover,
                ),
              ),
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 20.0),
                  child: Text(
                    'Buy Tickets',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
            ),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Avaliable Tickets',
              style: TextStyle(
                fontSize: 24,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 10),
            Expanded(
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.7,
                ),
                itemCount: movies.length,
                itemBuilder: (context, index) {
                  return MovieCard(
                    movie: movies[index],
                    label: 'Closed',
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class Movie {
  final String title;
  final String genre;
  final String imageUrl;

  Movie(this.title, this.genre, this.imageUrl);
}

class MovieCard extends StatelessWidget {
  final Movie movie;
  final String label;

  const MovieCard({required this.movie, required this.label});

  @override
  Widget build(BuildContext context) {
    return Card(
        color: Color(0xFF262837),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                child: Image.asset(
                  movie.imageUrl,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: 230,
                ),
              ),
              Center(
                heightFactor: 8,
                child: Positioned(
                  bottom: 8,
                  left: 8,
                  child: Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 10.0, vertical: 5.0),
                    decoration: BoxDecoration(
                      color: Colors.orange,
                      borderRadius: BorderRadius.circular(4.0),
                    ),
                    child: Text(
                      label,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
              // Padding(
              //   padding: const EdgeInsets.all(8.0),
              //   child: Column(
              //     crossAxisAlignment: CrossAxisAlignment.start,
              //     children: [
              //       Text(
              //         movie.title,
              //         style: TextStyle(
              //           fontSize: 16,
              //           color: Colors.white,
              //           fontWeight: FontWeight.bold,
              //         ),
              //       ),
              //       SizedBox(height: 4),
              //       Text(
              //         movie.genre,
              //         style: TextStyle(
              //           fontSize: 14,
              //           color: Colors.white70,
              //         ),
              //       ),
              //       SizedBox(height: 4),
              //       Container(
              //         padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              //         decoration: BoxDecoration(
              //           color: Color.fromARGB(255, 77, 22, 5),
              //           borderRadius: BorderRadius.circular(8),
              //         ),
              //         // child: Text(),
              //       ),
              //     ],
              //   ),
              // ),
            ],
          ),
        ]));
  }
}
